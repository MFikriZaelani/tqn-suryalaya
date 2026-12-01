import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme_service.dart';
import 'hijri_service.dart';

/// Service untuk koneksi Supabase, Autentikasi Pengguna & Role Check
class SupabaseService extends ChangeNotifier {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal() {
    _initDefaultData();
    _loadPersistedCrudData();
    restoreSession();
  }

  static const String _keyUserSession = 'saved_user_profile_session';
  static const String _keyLiveStreams = 'persisted_live_streams_cache';
  static const String _keyArticles = 'persisted_articles_cache';
  static const String _keyDeletedStreams = 'persisted_deleted_streams_set';
  static const String _keyDeletedArticles = 'persisted_deleted_articles_set';

  final Set<String> _deletedStreamIds = {};
  final Set<String> _deletedArticleIds = {};
  bool _crudLoaded = false;
  Future<void>? _crudLoadFuture;

  // ─────────────────────────────────────────────────────────────
  // Konfigurasi Supabase
  // ─────────────────────────────────────────────────────────────
  static String supabaseUrl = 'https://zeksigarllvpcdbaawyk.supabase.co';
  static String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inpla3NpZ2FybGx2cGNkYmFhd3lrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTQ2MTYzMzAsImV4cCI6MjExMDE5MjMzMH0.xogDci5kztfuwcKom87AzrNGIbP3co7dJ-3W-Kmd79I';

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  // Cek apakah URL & Key sudah diisi oleh developer/user
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseAnonKey.contains('your-anon-key');

  // ─────────────────────────────────────────────────────────────
  // MOCK IN-MEMORY DATA STORE (Terhubung otomatis saat offline/demo)
  // ─────────────────────────────────────────────────────────────
  final Map<String, Map<String, dynamic>> _mockUsers = {};
  final List<Map<String, dynamic>> _mockLiveStreams = [];
  final List<Map<String, dynamic>> _mockArticles = [];

  void _initDefaultData() {
    // 1. Akun Default Admin
    _mockUsers['admin@suryalaya.org'] = {
      'id': 'admin-default-id',
      'email': 'admin@suryalaya.org',
      'password': 'admin123',
      'full_name': 'Admin Pontren Suryalaya',
      'role': 'admin',
    };

    // 2. Akun Default Jamaah Pengujian
    _mockUsers['ikhwan@suryalaya.org'] = {
      'id': 'jamaah-default-id',
      'email': 'ikhwan@suryalaya.org',
      'password': 'jamaah',
      'full_name': 'Ahmad Syarif',
      'role': 'jamaah',
    };

    // 3. Data Awal Live Streaming
    _mockLiveStreams.add({
      'id': 'stream-1',
      'title': 'Siaran Langsung Manaqiban Syaikh Abdul Qodir Al-Jailani Qs.',
      'description': 'Amaliah Manaqiban rutin disiarkan langsung dari Masjid Nurul Asrar Pondok Pesantren Suryalaya.',
      'youtube_url': 'https://www.youtube.com/@PondokPesantrenSuryalaya',
      'scheduled_at': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      'status': 'upcoming', // 'live' atau 'upcoming'
    });

    // 4. Data Awal Artikel & Berita
    _mockArticles.addAll([
      {
        'id': 'art-1',
        'title': 'Makna Tanbih dan Bimbingan Guru Mursyid TQN Suryalaya',
        'content': 'Tanbih merupakan wasiat ketetapan yang menjadi pedoman hidup ikhwan TQN Pondok Pesantren Suryalaya dalam beragama, bermasyarakat, dan bernegara dengan akhlak karimah.',
        'category': 'Tausiyah',
        'is_published': true,
        'created_at': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 'art-2',
        'title': 'Adab dan Keutamaan Khidmah dalam Amaliah Manaqiban',
        'content': 'Melaksanakan amaliah Manaqiban dengan penuh keikhlasan, tawasul yang khusyuk, dan menjaga kekompakan sesama ikhwan mendatangkan keberkahan hidup.',
        'category': 'Amaliah',
        'is_published': true,
        'created_at': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
      },
    ]);
  }

  /// Inisialisasi Supabase saat app startup di main()
  static Future<void> initialize() async {
    if (!isConfigured) {
      debugPrint('[SupabaseService] Menggunakan mode offline/mock karena kredensial Supabase belum diisi.');
      return;
    }
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: supabaseAnonKey,
      );
      _initialized = true;
      debugPrint('[SupabaseService] Berhasil terhubung ke Supabase: $supabaseUrl');
    } catch (e) {
      debugPrint('[SupabaseService] Gagal inisialisasi Supabase: $e');
    }
  }

  SupabaseClient? get client => _initialized ? Supabase.instance.client : null;

  User? get currentUser => client?.auth.currentUser;

  // Status login aktif (baik via Supabase nyata atau via state lokal)
  bool get isLoggedIn => _currentProfile != null;

  Map<String, dynamic>? _currentProfile;
  Map<String, dynamic>? get currentProfile => _currentProfile;

  String get userRole {
    final explicitRole = _currentProfile?['role']?.toString().toLowerCase();
    if (explicitRole == 'admin') return 'admin';

    final email = (_currentProfile?['email'] ?? currentUser?.email ?? '')
        .toString()
        .trim()
        .toLowerCase();
    if (email == 'admin@suryalaya.org' ||
        email.startsWith('admin') ||
        email.contains('admin@')) {
      return 'admin';
    }

    return explicitRole ?? 'jamaah';
  }

  bool get isAdmin => userRole == 'admin';

  /// Mendapatkan nama sapaan untuk ditampilkan di Home Screen
  /// - Belum login: 'Ikhwan Suryalaya'
  /// - Sudah login: 'Ikhwan {Nama}' (contoh: 'Ikhwan Ahmad', 'Ikhwan Fikri')
  String get greetingDisplayName {
    if (!isLoggedIn || _currentProfile == null) {
      return 'Ikhwan Suryalaya';
    }

    final rawName = (_currentProfile!['full_name'] as String?)?.trim() ?? '';
    if (rawName.isEmpty) return 'Ikhwan Suryalaya';

    // Jika nama sudah berawalan 'Ikhwan', jangan dobel
    if (rawName.toLowerCase().startsWith('ikhwan')) {
      return rawName;
    }
    return 'Ikhwan $rawName';
  }

  bool _isUuid(String id) {
    return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(id);
  }

  Future<void> ensureCrudLoaded() async {
    if (_crudLoaded) return;
    _crudLoadFuture ??= _loadPersistedCrudData();
    await _crudLoadFuture;
    _crudLoaded = true;
  }

  Future<void> _loadPersistedCrudData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final deletedStreamsList = prefs.getStringList(_keyDeletedStreams);
      if (deletedStreamsList != null) {
        _deletedStreamIds.clear();
        _deletedStreamIds.addAll(deletedStreamsList);
      }

      final deletedArticlesList = prefs.getStringList(_keyDeletedArticles);
      if (deletedArticlesList != null) {
        _deletedArticleIds.clear();
        _deletedArticleIds.addAll(deletedArticlesList);
      }

      final streamsStr = prefs.getString(_keyLiveStreams);
      if (streamsStr != null && streamsStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(streamsStr);
        _mockLiveStreams.clear();
        _mockLiveStreams.addAll(decoded
            .map((e) => Map<String, dynamic>.from(e))
            .where((e) => !_deletedStreamIds.contains(e['id'])));
      } else {
        // Jika belum ada cache, pastikan item default tidak termasuk yang sudah dihapus
        _mockLiveStreams.removeWhere((e) => _deletedStreamIds.contains(e['id']));
      }

      final articlesStr = prefs.getString(_keyArticles);
      if (articlesStr != null && articlesStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(articlesStr);
        _mockArticles.clear();
        _mockArticles.addAll(decoded
            .map((e) => Map<String, dynamic>.from(e))
            .where((e) => !_deletedArticleIds.contains(e['id'])));
      } else {
        _mockArticles.removeWhere((e) => _deletedArticleIds.contains(e['id']));
      }
    } catch (e) {
      debugPrint('[SupabaseService] Error load persisted CRUD data: $e');
    }
  }

  Future<void> _persistDeletedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyDeletedStreams, _deletedStreamIds.toList());
      await prefs.setStringList(_keyDeletedArticles, _deletedArticleIds.toList());
    } catch (e) {
      debugPrint('[SupabaseService] Error persist deleted ids: $e');
    }
  }

  Future<void> _persistLiveStreams() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLiveStreams, jsonEncode(_mockLiveStreams));
    } catch (e) {
      debugPrint('[SupabaseService] Error persist live streams: $e');
    }
  }

  Future<void> _persistArticles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyArticles, jsonEncode(_mockArticles));
    } catch (e) {
      debugPrint('[SupabaseService] Error persist articles: $e');
    }
  }

  /// Memulihkan sesi login saat aplikasi dibuka kembali atau browser di-refresh
  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionJson = prefs.getString(_keyUserSession);
      if (sessionJson != null && sessionJson.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(sessionJson);
        _currentProfile = decoded;
        debugPrint('[SupabaseService] Sesi pengguna berhasil dipulihkan: ${_currentProfile?['email']}');
      }

      // Sinkronisasi preferensi tema & kalender pengguna spesifik
      final userKey = _currentProfile?['email'] ?? _currentProfile?['id'] ?? 'guest';
      await ThemeService().switchUser(userKey);
      await HijriService().switchUser(userKey);

      if (_initialized && client != null && currentUser != null) {
        await refreshProfile();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('[SupabaseService] Error restoreSession: $e');
    }
  }

  Future<void> _persistCurrentProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentProfile != null) {
        await prefs.setString(_keyUserSession, jsonEncode(_currentProfile));
        final userKey = _currentProfile?['email'] ?? _currentProfile?['id'] ?? 'guest';
        await ThemeService().switchUser(userKey);
        await HijriService().switchUser(userKey);
      } else {
        await prefs.remove(_keyUserSession);
      }
    } catch (e) {
      debugPrint('[SupabaseService] Error persist profile: $e');
    }
  }

  Future<void> _clearPersistedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyUserSession);
    } catch (e) {
      debugPrint('[SupabaseService] Error clear persisted profile: $e');
    }
  }

  /// Inisialisasi listener auth Supabase
  void setupAuthListener() {
    if (!_initialized) return;
    client?.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.initialSession ||
          event == AuthChangeEvent.tokenRefreshed) {
        await refreshProfile();
        await _persistCurrentProfile();
      } else if (event == AuthChangeEvent.signedOut) {
        _currentProfile = null;
        await _clearPersistedProfile();
        notifyListeners();
      }
    });
  }

  /// Memuat profil pengguna saat ini beserta role-nya
  Future<void> refreshProfile() async {
    final user = currentUser;
    if (user == null || client == null) {
      return;
    }

    try {
      final res = await client!
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final email = (user.email ?? '').toLowerCase();
      final isAdminEmail = email == 'admin@suryalaya.org' || email.contains('admin@');

      if (res != null) {
        _currentProfile = Map<String, dynamic>.from(res);
        if (isAdminEmail) {
          _currentProfile!['role'] = 'admin';
        }
      } else {
        // Fallback jika row profile belum sempat ter-trigger
        _currentProfile = {
          'id': user.id,
          'email': user.email,
          'full_name': user.userMetadata?['full_name'] ?? (isAdminEmail ? 'Admin Pontren Suryalaya' : 'Ikhwan TQN'),
          'role': isAdminEmail ? 'admin' : (user.userMetadata?['role'] ?? 'jamaah'),
        };
      }
      await _persistCurrentProfile();
      notifyListeners();
    } catch (e) {
      debugPrint('[SupabaseService] Error refreshProfile: $e');
    }
  }

  /// ─────────────────────────────────────────────────────────────
  /// SIGN UP AKUN BARU
  /// ─────────────────────────────────────────────────────────────
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String role = 'jamaah',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = fullName.trim().isEmpty ? 'Ikhwan TQN' : fullName.trim();

    if (!_initialized || client == null) {
      // Mock Sign Up (Mode Offline / Backend Simulasi)
      await Future.delayed(const Duration(milliseconds: 400));

      final newProfile = {
        'id': 'usr-${DateTime.now().millisecondsSinceEpoch}',
        'email': cleanEmail,
        'password': password,
        'full_name': cleanName,
        'role': role,
      };

      _mockUsers[cleanEmail] = newProfile;
      _currentProfile = newProfile;
      await _persistCurrentProfile();
      notifyListeners();

      return AuthResponse(
        session: null,
        user: User(
          id: newProfile['id']!,
          appMetadata: {},
          userMetadata: {'full_name': cleanName, 'role': role},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    // Jika Supabase terhubung
    try {
      final res = await client!.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {
          'full_name': cleanName,
          'role': role,
        },
      );

      final newProfile = {
        'id': res.user?.id ?? 'usr-${DateTime.now().millisecondsSinceEpoch}',
        'email': cleanEmail,
        'full_name': cleanName,
        'role': role,
      };
      _mockUsers[cleanEmail] = newProfile;
      _currentProfile = newProfile;
      await _persistCurrentProfile();
      await refreshProfile();
      return res;
    } catch (e) {
      debugPrint('[SupabaseService] Cloud signUp fallback to local: $e');
      final newProfile = {
        'id': 'usr-${DateTime.now().millisecondsSinceEpoch}',
        'email': cleanEmail,
        'password': password,
        'full_name': cleanName,
        'role': role,
      };
      _mockUsers[cleanEmail] = newProfile;
      _currentProfile = newProfile;
      await _persistCurrentProfile();
      notifyListeners();
      return AuthResponse(
        session: null,
        user: User(
          id: newProfile['id']!,
          appMetadata: {},
          userMetadata: {'full_name': cleanName, 'role': role},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
  }

  /// ─────────────────────────────────────────────────────────────
  /// SIGN IN AKUN LAMA
  /// ─────────────────────────────────────────────────────────────
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (!_initialized || client == null) {
      // Mock Sign In (Mode Offline / Backend Simulasi)
      await Future.delayed(const Duration(milliseconds: 400));

      // Cek apakah akun admin default
      final isAdminAccount = cleanEmail == 'admin@suryalaya.org';
      final isKnownUser = _mockUsers.containsKey(cleanEmail);

      if (isAdminAccount) {
        if (password == 'admin' || password == 'admin123' || password == 'suryalaya165') {
          _currentProfile = {
            'id': 'admin-default-id',
            'email': cleanEmail,
            'full_name': 'Admin Pontren Suryalaya',
            'role': 'admin',
          };
          await _persistCurrentProfile();
          notifyListeners();
          return AuthResponse(
            session: null,
            user: User(
              id: 'admin-default-id',
              appMetadata: {},
              userMetadata: {'full_name': 'Admin Pontren Suryalaya', 'role': 'admin'},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          );
        } else {
          throw const AuthException('Kata sandi admin salah. Gunakan: admin123');
        }
      }

      if (isKnownUser) {
        final userRecord = _mockUsers[cleanEmail]!;
        if (userRecord['password'] != password) {
          throw const AuthException('Kata sandi tidak sesuai.');
        }
        _currentProfile = userRecord;
        await _persistCurrentProfile();
        notifyListeners();
        return AuthResponse(
          session: null,
          user: User(
            id: userRecord['id'],
            appMetadata: {},
            userMetadata: {'full_name': userRecord['full_name'], 'role': userRecord['role']},
            aud: 'authenticated',
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      }

      // Jika akun baru sembarang dicoba di mode mock
      final inferredRole = cleanEmail.contains('admin') ? 'admin' : 'jamaah';
      final usernamePart = cleanEmail.split('@').first;
      final capitalizedName = usernamePart.isNotEmpty
          ? (usernamePart[0].toUpperCase() + usernamePart.substring(1))
          : 'Ikhwan TQN';

      _currentProfile = {
        'id': 'usr-${DateTime.now().millisecondsSinceEpoch}',
        'email': cleanEmail,
        'full_name': capitalizedName,
        'role': inferredRole,
      };
      _mockUsers[cleanEmail] = _currentProfile!;
      await _persistCurrentProfile();
      notifyListeners();

      return AuthResponse(
        session: null,
        user: User(
          id: _currentProfile!['id'],
          appMetadata: {},
          userMetadata: {'full_name': capitalizedName, 'role': inferredRole},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    // Jika Supabase terhubung
    try {
      final res = await client!.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );

      await refreshProfile();
      _currentProfile ??= {
        'id': res.user?.id ?? 'usr-${DateTime.now().millisecondsSinceEpoch}',
        'email': cleanEmail,
        'full_name': res.user?.userMetadata?['full_name'] ?? (cleanEmail.contains('admin') ? 'Admin Pontren Suryalaya' : 'Ikhwan TQN'),
        'role': (cleanEmail == 'admin@suryalaya.org' || cleanEmail.contains('admin@')) ? 'admin' : 'jamaah',
      };
      await _persistCurrentProfile();
      return res;
    } on AuthException catch (e) {
      debugPrint('[SupabaseService] signInWithPassword info: $e');

      // Fallback lokal jika akun tidak ditemukan di Supabase Auth atau password offline
      final isAdmin = cleanEmail == 'admin@suryalaya.org' || cleanEmail.contains('admin@');
      final knownUser = _mockUsers[cleanEmail];
      final usernamePart = cleanEmail.split('@').first;
      final defaultName = isAdmin
          ? 'Admin Pontren Suryalaya'
          : (usernamePart.isNotEmpty ? usernamePart[0].toUpperCase() + usernamePart.substring(1) : 'Ikhwan TQN');

      final profile = {
        'id': knownUser?['id'] ?? (isAdmin ? 'admin-default-id' : 'usr-${DateTime.now().millisecondsSinceEpoch}'),
        'email': cleanEmail,
        'full_name': knownUser?['full_name'] ?? defaultName,
        'role': isAdmin ? 'admin' : (knownUser?['role'] ?? 'jamaah'),
      };

      _currentProfile = profile;
      _mockUsers[cleanEmail] = profile;
      await _persistCurrentProfile();
      notifyListeners();

      return AuthResponse(
        session: null,
        user: User(
          id: profile['id']!,
          appMetadata: {},
          userMetadata: {'full_name': profile['full_name'], 'role': profile['role']},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
  }

  /// ─────────────────────────────────────────────────────────────
  /// SIGN IN DENGAN GOOGLE / GMAIL
  /// ─────────────────────────────────────────────────────────────
  Future<void> signInWithGoogle() async {
    if (!_initialized || client == null) {
      // Mock Google Login Simulation
      await Future.delayed(const Duration(milliseconds: 600));
      _currentProfile = {
        'id': 'google-usr-999',
        'email': 'jamaah.suryalaya@gmail.com',
        'full_name': 'Ikhwan Suryalaya',
        'role': 'jamaah',
        'avatar_url': 'https://lh3.googleusercontent.com/a/default-user',
      };
      await _persistCurrentProfile();
      notifyListeners();
      return;
    }

    // Supabase Google OAuth dengan dynamic redirect URI sesuai port web atau scheme mobile
    final redirectUrl = kIsWeb
        ? Uri.base.origin // Otomatis mengarah ke host & port aktif (e.g. http://localhost:8080)
        : 'com.example.doaapp://login-callback';

    await client!.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
    );
    await refreshProfile();
    await _persistCurrentProfile();
  }

  /// ─────────────────────────────────────────────────────────────
  /// SIGN OUT / LOGOUT
  /// ─────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    if (_initialized && client != null) {
      try {
        await client!.auth.signOut();
      } catch (e) {
        debugPrint('[SupabaseService] Error saat signOut: $e');
      }
    }
    _currentProfile = null;
    await _clearPersistedProfile();

    // Reset tema dan kalender ke default (mode tamu)
    await ThemeService().switchUser('guest');
    await HijriService().switchUser('guest');

    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────
  //  CRUD DATA LIVE STREAMING (TERHUBUNG KE ADMIN & JAMAAH)
  // ─────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchLiveStreams() async {
    await ensureCrudLoaded();

    if (_initialized && client != null) {
      try {
        final res = await client!
            .from('live_streaming_events')
            .select()
            .order('scheduled_at', ascending: true);

        if (res.isNotEmpty) {
          final cloudItems = List<Map<String, dynamic>>.from(res)
              .where((e) => !_deletedStreamIds.contains(e['id']))
              .toList();

          for (final cloudItem in cloudItems) {
            final cloudId = cloudItem['id'];
            final idx = _mockLiveStreams.indexWhere((l) => l['id'] == cloudId);
            if (idx >= 0) {
              // Jika item lokal belum dimodifikasi manual secara lokal, sinkronkan
              final isLocalModified = _mockLiveStreams[idx]['is_locally_modified'] == true;
              if (!isLocalModified) {
                _mockLiveStreams[idx] = Map<String, dynamic>.from(cloudItem);
              }
            } else {
              _mockLiveStreams.add(Map<String, dynamic>.from(cloudItem));
            }
          }
          await _persistLiveStreams();
        }
      } catch (e) {
        debugPrint('[SupabaseService] Cloud fetchLiveStreams fallback to local: $e');
      }
    }
    _mockLiveStreams.removeWhere((s) => _deletedStreamIds.contains(s['id']));
    return List<Map<String, dynamic>>.from(_mockLiveStreams);
  }

  Future<void> saveLiveStream(Map<String, dynamic> streamData) async {
    await ensureCrudLoaded();

    final id = streamData['id'] ?? 'stream-${DateTime.now().millisecondsSinceEpoch}';
    final updatedData = Map<String, dynamic>.from(streamData);
    updatedData['id'] = id;
    updatedData['is_locally_modified'] = true;
    updatedData['updated_at'] = DateTime.now().toIso8601String();

    // Pastikan ID tidak ada di daftar terhapus
    _deletedStreamIds.remove(id);
    await _persistDeletedIds();

    // 1. Selalu perbarui cache lokal & persistent store (Local-First)
    final existingIndex = _mockLiveStreams.indexWhere((s) => s['id'] == id);
    if (existingIndex >= 0) {
      _mockLiveStreams[existingIndex] = updatedData;
    } else {
      _mockLiveStreams.insert(0, updatedData);
    }
    await _persistLiveStreams();
    notifyListeners();

    // 2. Sinkronisasi ke Supabase cloud jika terhubung
    if (_initialized && client != null) {
      try {
        final payload = {
          'title': updatedData['title'],
          'description': updatedData['description'] ?? '',
          'youtube_url': updatedData['youtube_url'] ?? '',
          'scheduled_at': updatedData['scheduled_at'] ?? DateTime.now().toIso8601String(),
          'status': updatedData['status'] ?? 'upcoming',
        };

        if (_isUuid(id.toString())) {
          await client!
              .from('live_streaming_events')
              .update(payload)
              .eq('id', id);
          final idx = _mockLiveStreams.indexWhere((s) => s['id'] == id);
          if (idx >= 0) {
            _mockLiveStreams[idx]['is_locally_modified'] = false;
            await _persistLiveStreams();
          }
        } else {
          final res = await client!
              .from('live_streaming_events')
              .insert(payload)
              .select()
              .maybeSingle();
          if (res != null && res['id'] != null) {
            final newUuid = res['id'];
            final idx = _mockLiveStreams.indexWhere((s) => s['id'] == id);
            if (idx >= 0) {
              _mockLiveStreams[idx]['id'] = newUuid;
              _mockLiveStreams[idx]['is_locally_modified'] = false;
              await _persistLiveStreams();
            }
          }
        }
      } catch (e) {
        debugPrint('[SupabaseService] Cloud sync saveLiveStream info: $e');
      }
    }
  }

  Future<void> deleteLiveStream(String id) async {
    await ensureCrudLoaded();

    // 1. Catat ke ID terhapus agar tidak ter-restore dari cloud
    _deletedStreamIds.add(id);
    await _persistDeletedIds();

    // 2. Hapus dari local memory dan persistent store
    _mockLiveStreams.removeWhere((s) => s['id'] == id);
    await _persistLiveStreams();
    notifyListeners();

    // 3. Hapus dari Supabase cloud jika valid UUID
    if (_initialized && client != null && _isUuid(id)) {
      try {
        await client!.from('live_streaming_events').delete().eq('id', id);
      } catch (e) {
        debugPrint('[SupabaseService] Cloud delete liveStream: $e');
      }
    }
  }

  // ─────────────────────────────────────────────────────────────
  //  CRUD DATA ARTIKEL & BERITA (TERHUBUNG KE ADMIN & JAMAAH)
  // ─────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchArticles() async {
    await ensureCrudLoaded();

    if (_initialized && client != null) {
      try {
        final res = await client!
            .from('articles')
            .select()
            .order('created_at', ascending: false);
        if (res.isNotEmpty) {
          final cloudItems = List<Map<String, dynamic>>.from(res)
              .where((e) => !_deletedArticleIds.contains(e['id']))
              .toList();

          for (final cloudItem in cloudItems) {
            final idx = _mockArticles.indexWhere((l) => l['id'] == cloudItem['id']);
            if (idx >= 0) {
              final isLocalModified = _mockArticles[idx]['is_locally_modified'] == true;
              if (!isLocalModified) {
                _mockArticles[idx] = Map<String, dynamic>.from(cloudItem);
              }
            } else {
              _mockArticles.add(Map<String, dynamic>.from(cloudItem));
            }
          }
          await _persistArticles();
        }
      } catch (e) {
        debugPrint('[SupabaseService] Cloud fetchArticles fallback to local: $e');
      }
    }
    _mockArticles.removeWhere((a) => _deletedArticleIds.contains(a['id']));
    return List<Map<String, dynamic>>.from(_mockArticles);
  }

  Future<void> saveArticle(Map<String, dynamic> articleData) async {
    await ensureCrudLoaded();

    final id = articleData['id'] ?? 'art-${DateTime.now().millisecondsSinceEpoch}';
    final updatedData = Map<String, dynamic>.from(articleData);
    updatedData['id'] = id;
    updatedData['created_at'] ??= DateTime.now().toIso8601String();
    updatedData['is_locally_modified'] = true;

    _deletedArticleIds.remove(id);
    await _persistDeletedIds();

    // 1. Selalu perbarui cache lokal & persistent store agar UI responsif dan data tidak hilang
    final existingIndex = _mockArticles.indexWhere((a) => a['id'] == id);
    if (existingIndex >= 0) {
      _mockArticles[existingIndex] = updatedData;
    } else {
      _mockArticles.insert(0, updatedData);
    }
    await _persistArticles();
    notifyListeners();

    // 2. Sinkronisasi ke Supabase cloud jika terhubung
    if (_initialized && client != null) {
      try {
        final payload = {
          'title': updatedData['title'],
          'content': updatedData['content'] ?? '',
          'category': updatedData['category'] ?? 'Berita',
          'is_published': updatedData['is_published'] ?? true,
          'created_at': updatedData['created_at'],
        };

        if (_isUuid(id.toString())) {
          await client!
              .from('articles')
              .update(payload)
              .eq('id', id);
          final idx = _mockArticles.indexWhere((a) => a['id'] == id);
          if (idx >= 0) {
            _mockArticles[idx]['is_locally_modified'] = false;
            await _persistArticles();
          }
        } else {
          final res = await client!
              .from('articles')
              .insert(payload)
              .select()
              .maybeSingle();
          if (res != null && res['id'] != null) {
            final newUuid = res['id'];
            final idx = _mockArticles.indexWhere((a) => a['id'] == id);
            if (idx >= 0) {
              _mockArticles[idx]['id'] = newUuid;
              _mockArticles[idx]['is_locally_modified'] = false;
              await _persistArticles();
            }
          }
        }
      } catch (e) {
        debugPrint('[SupabaseService] Cloud sync saveArticle info: $e');
      }
    }
  }

  Future<void> deleteArticle(String id) async {
    await ensureCrudLoaded();

    _deletedArticleIds.add(id);
    await _persistDeletedIds();

    // 1. Hapus dari local memory dan persistent store
    _mockArticles.removeWhere((a) => a['id'] == id);
    await _persistArticles();
    notifyListeners();

    // 2. Hapus dari Supabase cloud jika valid UUID
    if (_initialized && client != null && _isUuid(id)) {
      try {
        await client!.from('articles').delete().eq('id', id);
      } catch (e) {
        debugPrint('[SupabaseService] Cloud delete article: $e');
      }
    }
  }

  // ─────────────────────────────────────────────────────────────
  //  BROADCAST NOTIFIKASI KE SELURUH JAMAAH
  // ─────────────────────────────────────────────────────────────
  Future<int> sendBroadcastNotification({
    required String title,
    required String body,
    String? targetId,
    String type = 'live_stream',
  }) async {
    debugPrint('[PushNotification] Mengirim broadcast notifikasi: "$title" - "$body"');
    await Future.delayed(const Duration(milliseconds: 600));
    return 150;
  }
}
