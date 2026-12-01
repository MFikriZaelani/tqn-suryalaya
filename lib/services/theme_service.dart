import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal() {
    _loadThemeForActiveUser();
  }

  String _activeUserKey = 'guest';
  String get activeUserKey => _activeUserKey;
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  /// Mengganti pengguna aktif (saat login, restore session, atau logout)
  Future<void> switchUser(String? userKey) async {
    final cleanKey = (userKey == null || userKey.trim().isEmpty)
        ? 'guest'
        : userKey.trim().toLowerCase();

    _activeUserKey = cleanKey;
    await _loadThemeForActiveUser();
  }

  Future<void> _loadThemeForActiveUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'user_theme_$_activeUserKey';
      final saved = prefs.getString(key);

      if (saved == 'light') {
        _themeMode = ThemeMode.light;
      } else if (saved == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (saved == 'system') {
        _themeMode = ThemeMode.system;
      } else {
        // Default untuk akun yang belum pernah mengatur tema
        _themeMode = ThemeMode.system;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('[ThemeService] Error load theme for user $_activeUserKey: $e');
    }
  }

  bool isDarkMode(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();

      try {
        final prefs = await SharedPreferences.getInstance();
        String val = 'system';
        if (mode == ThemeMode.light) val = 'light';
        if (mode == ThemeMode.dark) val = 'dark';

        // Simpan khusus untuk akun yang sedang aktif
        await prefs.setString('user_theme_$_activeUserKey', val);
      } catch (e) {
        debugPrint('[ThemeService] Error save theme for user $_activeUserKey: $e');
      }
    }
  }

  void toggleTheme(BuildContext context) {
    if (isDarkMode(context)) {
      setThemeMode(ThemeMode.light);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }

  /// Sinkronisasi preferensi tema untuk pengguna tertentu
  Future<void> syncUserTheme(String? userId, {String? themePreference}) async {
    await switchUser(userId);
    if (themePreference != null && themePreference.isNotEmpty) {
      if (themePreference == 'light') {
        await setThemeMode(ThemeMode.light);
      } else if (themePreference == 'dark') {
        await setThemeMode(ThemeMode.dark);
      }
    }
  }
}
