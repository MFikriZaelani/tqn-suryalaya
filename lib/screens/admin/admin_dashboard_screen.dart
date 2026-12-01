import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../services/supabase_service.dart';
import '../../services/theme_service.dart';
import '../auth/login_screen.dart';
import '../main_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _activeNavIndex = 0; // 0: Live Streaming, 1: Artikel, 2: Kalender, 3: Konten & Audio
  final SupabaseService _supabase = SupabaseService();

  // Data State
  List<Map<String, dynamic>> _liveStreams = [];
  List<Map<String, dynamic>> _articles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final streams = await _supabase.fetchLiveStreams();
    final articles = await _supabase.fetchArticles();
    if (mounted) {
      setState(() {
        _liveStreams = streams;
        _articles = articles;
        _isLoading = false;
      });
    }
  }

  String _formatCardDate(dynamic rawDate) {
    if (rawDate == null) return '';
    try {
      final dt = DateTime.parse(rawDate.toString());
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      final hour = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $hour:$min WIB';
    } catch (_) {
      return rawDate.toString();
    }
  }

  void _showBroadcastDialog({
    required String title,
    required String defaultBody,
    String type = 'live_stream',
  }) {
    final titleCtrl = TextEditingController(text: title);
    final bodyCtrl = TextEditingController(text: defaultBody);
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = ThemeService().isDarkMode(context);
            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Colors.amber, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text('Kirim Notifikasi ke Jamaah', style: TextStyle(fontSize: 16)),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pesan notifikasi ini akan dikirim secara realtime ke seluruh HP jamaah yang menginstall aplikasi Uquudul Jumaan:',
                      style: TextStyle(fontSize: 12.5, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Notifikasi',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bodyCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Isi Pesan Notifikasi',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.message_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSending ? null : () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                  ),
                  onPressed: isSending
                      ? null
                      : () async {
                          setDialogState(() => isSending = true);
                          final count = await _supabase.sendBroadcastNotification(
                            title: titleCtrl.text,
                            body: bodyCtrl.text,
                            type: type,
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('🔔 Berhasil mengirimkan notifikasi ke $count perangkat jamaah!'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          }
                        },
                  icon: isSending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(isSending ? 'Mengirim...' : 'Kirim Sekarang'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete({required String title, required Future<void> Function() onConfirm}) {
    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = ThemeService().isDarkMode(context);
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 8),
              Text('Konfirmasi Hapus'),
            ],
          ),
          content: Text('Apakah Anda yakin ingin menghapus "$title"? Tindakan ini tidak dapat dibatalkan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await onConfirm();
                _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data berhasil dihapus.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _showLiveStreamFormDialog({Map<String, dynamic>? item}) {
    final isEditing = item != null;
    final titleCtrl = TextEditingController(text: item?['title'] ?? '');
    final descCtrl = TextEditingController(text: item?['description'] ?? '');
    final urlCtrl = TextEditingController(text: item?['youtube_url'] ?? 'https://youtube.com/live/');
    String status = item?['status'] ?? 'upcoming';

    DateTime scheduledDate = DateTime.now().add(const Duration(days: 1));
    if (item?['scheduled_at'] != null) {
      try {
        scheduledDate = DateTime.parse(item!['scheduled_at']);
      } catch (_) {}
    }

    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = ThemeService().isDarkMode(context);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            String formatSchedule(DateTime dt) {
              final days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
              final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
              final dayName = days[dt.weekday - 1];
              final mName = months[dt.month - 1];
              final hour = dt.hour.toString().padLeft(2, '0');
              final min = dt.minute.toString().padLeft(2, '0');
              return '$dayName, ${dt.day} $mName ${dt.year} - $hour:$min WIB';
            }

            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit_calendar_rounded : Icons.add_circle_outline_rounded,
                    color: isDark ? AppColors.darkGold : AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(isEditing ? 'Edit Jadwal & Siaran Live' : 'Jadwalkan Live Streaming Baru'),
                ],
              ),
              content: SizedBox(
                width: 520,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Judul Acara / Manaqiban',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: urlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Link Siaran YouTube / Streaming',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.link_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        items: const [
                          DropdownMenuItem(
                            value: 'upcoming',
                            child: Row(
                              children: [
                                Icon(Icons.schedule_rounded, color: Colors.blue, size: 18),
                                SizedBox(width: 8),
                                Text('Jadwal Mendatang (Upcoming)'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'live',
                            child: Row(
                              children: [
                                Icon(Icons.videocam_rounded, color: Colors.red, size: 18),
                                SizedBox(width: 8),
                                Text('Sedang Berlangsung (LIVE 🔴)'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'ended',
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_outline_rounded, color: Colors.grey, size: 18),
                                SizedBox(width: 8),
                                Text('Selesai (Ended)'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setDialogState(() => status = val);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Status Siaran',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Pemilih Tanggal & Waktu Siaran
                      InkWell(
                        onTap: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: scheduledDate,
                            firstDate: DateTime.now().subtract(const Duration(days: 30)),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (pickedDate != null && context.mounted) {
                            final pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(hour: scheduledDate.hour, minute: scheduledDate.minute),
                            );
                            if (pickedTime != null) {
                              setDialogState(() {
                                scheduledDate = DateTime(
                                  pickedDate.year,
                                  pickedDate.month,
                                  pickedDate.day,
                                  pickedTime.hour,
                                  pickedTime.minute,
                                );
                              });
                            }
                          }
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.withValues(alpha: 0.6)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month_rounded, color: AppColors.gold, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Jadwal Tayang Acara:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatSchedule(scheduledDate),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              const Text('Ubah', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi / Keterangan Acara',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                  ),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final payload = <String, dynamic>{
                      if (isEditing) 'id': item['id'],
                      'title': titleCtrl.text.trim(),
                      'youtube_url': urlCtrl.text.trim(),
                      'description': descCtrl.text.trim(),
                      'scheduled_at': scheduledDate.toIso8601String(),
                      'status': status,
                    };

                    final messenger = ScaffoldMessenger.of(context);
                    await _supabase.saveLiveStream(payload);

                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      await _loadData();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(isEditing ? 'Jadwal siaran berhasil diperbarui!' : 'Jadwal siaran baru berhasil disimpan!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );

                      if (!isEditing) {
                        // Tawarkan langsung kirim notifikasi jika baru dibuat
                        _showBroadcastDialog(
                          title: '🔴 Siaran Langsung: ${titleCtrl.text.trim()}',
                          defaultBody: 'Amaliah Manaqiban disiarkan langsung dari Pontren Suryalaya. Klik untuk menyimak siaran.',
                        );
                      }
                    }
                  },
                  icon: Icon(isEditing ? Icons.save_rounded : Icons.check_circle_outline_rounded, size: 18),
                  label: Text(isEditing ? 'Simpan Perubahan' : 'Simpan & Publikasikan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showArticleFormDialog({Map<String, dynamic>? item}) {
    final isEditing = item != null;
    final titleCtrl = TextEditingController(text: item?['title'] ?? '');
    final contentCtrl = TextEditingController(text: item?['content'] ?? '');
    String category = item?['category'] ?? 'Berita';
    bool isPublished = item?['is_published'] ?? true;

    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = ThemeService().isDarkMode(context);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit_note_rounded : Icons.post_add_rounded,
                    color: isDark ? AppColors.darkGold : AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(isEditing ? 'Edit Artikel / Berita' : 'Buat Artikel / Berita Baru'),
                ],
              ),
              content: SizedBox(
                width: 580,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Judul Artikel',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: category,
                              items: ['Berita', 'Tausiyah', 'Agenda', 'Khidmah']
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setDialogState(() => category = val);
                              },
                              decoration: const InputDecoration(
                                labelText: 'Kategori',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.category_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Publikasikan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              subtitle: Text(isPublished ? 'Terlihat Jamaah' : 'Draft', style: const TextStyle(fontSize: 11)),
                              value: isPublished,
                              activeThumbColor: AppColors.primary,
                              onChanged: (val) => setDialogState(() => isPublished = val),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: contentCtrl,
                        maxLines: 7,
                        decoration: const InputDecoration(
                          labelText: 'Isi Artikel / Berita Lengkap',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                  ),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final payload = <String, dynamic>{
                      if (isEditing) 'id': item['id'],
                      'title': titleCtrl.text.trim(),
                      'content': contentCtrl.text.trim(),
                      'category': category,
                      'is_published': isPublished,
                      'created_at': item?['created_at'] ?? DateTime.now().toIso8601String(),
                    };

                    await _supabase.saveArticle(payload);

                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      _loadData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEditing ? 'Artikel berhasil diperbarui!' : 'Artikel baru berhasil dipublikasikan!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );

                      if (!isEditing && isPublished) {
                        _showBroadcastDialog(
                          title: '📰 Berita Baru: ${titleCtrl.text.trim()}',
                          defaultBody: 'Baca artikel & tausiyah terbaru seputar Pontren Suryalaya di aplikasi.',
                          type: 'article',
                        );
                      }
                    }
                  },
                  icon: Icon(isEditing ? Icons.save_rounded : Icons.send_rounded, size: 18),
                  label: Text(isEditing ? 'Simpan Perubahan' : 'Publikasikan Artikel'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();
    final isDark = themeService.isDarkMode(context);
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 800;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F1813) : const Color(0xFFF3F5F4),
      body: Row(
        children: [
          // ─── SIDEBAR NAVIGASI (DESKTOP/WEB) ───
          if (!isMobile)
            Container(
              width: 260,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF14201A) : AppColors.primaryDark,
                border: Border(
                  right: BorderSide(
                    color: isDark ? AppColors.darkBorder : Colors.white10,
                  ),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // Logo Pontren
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.goldLight, width: 1.5),
                        ),
                        child: const Icon(Icons.mosque_rounded, color: AppColors.goldLight, size: 24),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ADMIN PANEL',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              color: AppColors.goldLight,
                            ),
                          ),
                          Text(
                            'Pontren Suryalaya',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Divider(color: Colors.white12, height: 1),
                  const SizedBox(height: 12),

                  // Menu Items
                  _buildSidebarItem(0, 'Jadwal Live Streaming', Icons.live_tv_rounded),
                  _buildSidebarItem(1, 'Artikel & Berita', Icons.newspaper_rounded),
                  _buildSidebarItem(2, 'Kalender Sebelasan', Icons.calendar_month_rounded),
                  _buildSidebarItem(3, 'Konten Statis & Audio', Icons.audiotrack_rounded),

                  const Spacer(),
                  const Divider(color: Colors.white12, height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_android_rounded, color: AppColors.goldLight),
                    title: const Text('Mode Jamaah (Mobile)', style: TextStyle(color: Colors.white, fontSize: 13)),
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const MainScreen()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                    title: const Text('Keluar (Logout)', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    onTap: () async {
                      await _supabase.signOut();
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

          // ─── MAIN CONTENT AREA ───
          Expanded(
            child: Column(
              children: [
                // Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCardBg : Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (isMobile) ...[
                        IconButton(
                          icon: const Icon(Icons.menu_rounded),
                          onPressed: () => _showMobileNavDrawer(context),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        _getTabTitle(),
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      // Admin Profile Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.admin_panel_settings_rounded, size: 16, color: AppColors.goldDark),
                            const SizedBox(width: 6),
                            Text(
                              _supabase.currentProfile?['full_name'] ?? 'Admin Suryalaya',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.goldDark),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                        onPressed: () => themeService.toggleTheme(context),
                      ),
                    ],
                  ),
                ),

                // Content Body
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildActiveContent(isDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTabTitle() {
    switch (_activeNavIndex) {
      case 0:
        return 'Manajemen Jadwal & Live Streaming';
      case 1:
        return 'Manajemen Artikel & Berita Pesantren';
      case 2:
        return 'Manajemen Kalender Sebelasan (Manaqiban)';
      case 3:
        return 'Manajemen Konten Amaliah & File Audio';
      default:
        return 'Dashboard Admin';
    }
  }

  Widget _buildSidebarItem(int index, String label, IconData icon) {
    final isSelected = _activeNavIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.gold.withValues(alpha: 0.25) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: isSelected ? AppColors.goldLight : Colors.white60,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.white70,
          ),
        ),
        onTap: () => setState(() => _activeNavIndex = index),
      ),
    );
  }

  void _showMobileNavDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSidebarItem(0, 'Jadwal Live Streaming', Icons.live_tv_rounded),
            _buildSidebarItem(1, 'Artikel & Berita', Icons.newspaper_rounded),
            _buildSidebarItem(2, 'Kalender Sebelasan', Icons.calendar_month_rounded),
            _buildSidebarItem(3, 'Konten Statis & Audio', Icons.audiotrack_rounded),
          ],
        );
      },
    );
  }

  Widget _buildActiveContent(bool isDark) {
    switch (_activeNavIndex) {
      case 0:
        return _buildLiveStreamTab(isDark);
      case 1:
        return _buildArticlesTab(isDark);
      case 2:
        return _buildCalendarAdminTab(isDark);
      case 3:
        return _buildStaticContentTab(isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  // ─── TAB 1: LIVE STREAMING ───
  Widget _buildLiveStreamTab(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Siaran & Live Streaming',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kelola link siaran YouTube, jadwalkan acara, edit, atau kirim notifikasi ke HP jamaah.',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _showLiveStreamFormDialog(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Jadwal Live Baru'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _liveStreams.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.live_tv_rounded, size: 56, color: Colors.grey.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        const Text('Belum ada jadwal siaran live', style: TextStyle(color: Colors.grey, fontSize: 15)),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _showLiveStreamFormDialog(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Siaran Pertama'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _liveStreams.length,
                    itemBuilder: (context, i) {
                      final item = _liveStreams[i];
                      final status = item['status'] ?? 'upcoming';
                      final isCurrentlyLive = status == 'live';
                      final isEnded = status == 'ended';

                      return Card(
                        color: isDark ? AppColors.darkCardBg : Colors.white,
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isCurrentlyLive
                                ? Colors.red.withValues(alpha: 0.4)
                                : isDark
                                    ? AppColors.darkBorder
                                    : Colors.black.withValues(alpha: 0.05),
                          ),
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: isCurrentlyLive
                                  ? Colors.red
                                  : isEnded
                                      ? Colors.grey
                                      : AppColors.gold,
                              child: Icon(
                                isCurrentlyLive
                                    ? Icons.videocam_rounded
                                    : isEnded
                                        ? Icons.check_rounded
                                        : Icons.calendar_today_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['title'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isCurrentlyLive
                                        ? Colors.red.withValues(alpha: 0.15)
                                        : isEnded
                                            ? Colors.grey.withValues(alpha: 0.15)
                                            : Colors.blue.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: isCurrentlyLive
                                          ? Colors.red
                                          : isEnded
                                              ? Colors.grey
                                              : Colors.blue,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    isCurrentlyLive
                                        ? '🔴 SEDANG LIVE'
                                        : isEnded
                                            ? 'SELESAI'
                                            : 'AKAN DATANG',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isCurrentlyLive
                                          ? Colors.red
                                          : isEnded
                                              ? Colors.grey.shade400
                                              : Colors.blue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (item['scheduled_at'] != null) ...[
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time_rounded, size: 14, color: AppColors.gold),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatCardDate(item['scheduled_at']),
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                    ],
                                    Row(
                                      children: [
                                        const Icon(Icons.link_rounded, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            item['youtube_url'] ?? '-',
                                            style: TextStyle(
                                              color: isDark ? AppColors.darkGold : AppColors.primary,
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if ((item['description'] ?? '').toString().isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        item['description'] ?? '',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            trailing: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                // Tombol Edit
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                                    side: BorderSide(
                                      color: isDark ? AppColors.darkGold.withValues(alpha: 0.6) : AppColors.primary.withValues(alpha: 0.6),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () => _showLiveStreamFormDialog(item: item),
                                  icon: const Icon(Icons.edit_rounded, size: 15),
                                  label: const Text('Edit', style: TextStyle(fontSize: 12)),
                                ),
                                // Tombol Push Notification ke Jamaah
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () {
                                    _showBroadcastDialog(
                                      title: '🔴 Siaran Langsung: ${item['title']}',
                                      defaultBody: 'Siaran langsung Manaqiban Pondok Pesantren Suryalaya sedang dimulai. Mari kita simak bersama.',
                                    );
                                  },
                                  icon: const Icon(Icons.notifications_active_rounded, size: 15),
                                  label: const Text('Notifikasi', style: TextStyle(fontSize: 12)),
                                ),
                                // Tombol Hapus dengan Konfirmasi
                                IconButton(
                                  tooltip: 'Hapus Siaran',
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                                  onPressed: () {
                                    _confirmDelete(
                                      title: item['title'] ?? 'Siaran Live',
                                      onConfirm: () => _supabase.deleteLiveStream(item['id']),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ─── TAB 2: ARTIKEL ───
  Widget _buildArticlesTab(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Artikel & Berita Pesantren',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tulis tausiyah, berita, agenda kegiatan, edit isi artikel, atau siarkan ke aplikasi jamaah.',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _showArticleFormDialog(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tulis Artikel Baru'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _articles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.newspaper_rounded, size: 56, color: Colors.grey.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        const Text('Belum ada artikel atau berita', style: TextStyle(color: Colors.grey, fontSize: 15)),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _showArticleFormDialog(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Buat Artikel Pertama'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _articles.length,
                    itemBuilder: (context, i) {
                      final item = _articles[i];
                      final isPublished = item['is_published'] ?? true;

                      return Card(
                        color: isDark ? AppColors.darkCardBg : Colors.white,
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isDark ? AppColors.darkBorder : Colors.black.withValues(alpha: 0.05),
                          ),
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary,
                              child: const Icon(Icons.article_rounded, color: Colors.white, size: 20),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['title'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: (isDark ? AppColors.darkGold : AppColors.primary).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item['category'] ?? 'Berita',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.darkGold : AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isPublished
                                        ? Colors.green.withValues(alpha: 0.12)
                                        : Colors.orange.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isPublished ? 'Tayang' : 'Draft',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isPublished ? Colors.green : Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                item['content'] ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ),
                            trailing: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                // Tombol Edit
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                                    side: BorderSide(
                                      color: isDark ? AppColors.darkGold.withValues(alpha: 0.6) : AppColors.primary.withValues(alpha: 0.6),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () => _showArticleFormDialog(item: item),
                                  icon: const Icon(Icons.edit_rounded, size: 15),
                                  label: const Text('Edit', style: TextStyle(fontSize: 12)),
                                ),
                                // Tombol Notifikasi
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () {
                                    _showBroadcastDialog(
                                      title: '📰 Artikel Baru: ${item['title']}',
                                      defaultBody: 'Baca tausiyah & pengumuman resmi terbaru di aplikasi Uquudul Jumaan.',
                                      type: 'article',
                                    );
                                  },
                                  icon: const Icon(Icons.notifications_active_rounded, size: 15),
                                  label: const Text('Notifikasi', style: TextStyle(fontSize: 12)),
                                ),
                                // Tombol Hapus dengan Konfirmasi
                                IconButton(
                                  tooltip: 'Hapus Artikel',
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                                  onPressed: () {
                                    _confirmDelete(
                                      title: item['title'] ?? 'Artikel',
                                      onConfirm: () => _supabase.deleteArticle(item['id']),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ─── TAB 3: KALENDER SEBELASAN ───
  Widget _buildCalendarAdminTab(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          Text(
            'Pengaturan Resmi Kalender Sebelasan (Manaqib)',
            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ketetapan hisab rukyat resmi Pondok Pesantren Suryalaya dan aturan pengalihan hari Jumat ke Sabtu:',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Card(
            color: isDark ? AppColors.darkCardBg : Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('⚙️ Aturan Baku Pengalihan Jumat -> Sabtu', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Status: AKTIF (Otomatis dialihkan ke Sabtu tanggal 12 Hijriah jika tanggal 11 jatuh pada hari Jumat).'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      _showBroadcastDialog(
                        title: '📅 Pengumuman Jadwal Manaqiban',
                        defaultBody: 'Pemberitahuan resmi jadwal amaliah Manaqiban bulan ini dari Pontren Suryalaya.',
                        type: 'calendar',
                      );
                    },
                    icon: const Icon(Icons.notifications_active_rounded, size: 16),
                    label: const Text('Broadcast Pengumuman Jadwal ke Jamaah'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── TAB 4: KONTEN STATIS & AUDIO ───
  Widget _buildStaticContentTab(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          Text(
            'Kelola File Audio & Teks Amaliah',
            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildContentAudioTile('Audio Dzikir Wiridan', 'assets/data/dikir_wiridan.mp3', isDark),
          _buildContentAudioTile('Audio Dzikir Khataman', 'assets/data/dikir_khatam.mp3', isDark),
          _buildContentAudioTile('Audio Shalawat Bani Hasyim (Manaqib)', 'assets/data/bani_hasyim.mp3', isDark),
        ],
      ),
    );
  }

  Widget _buildContentAudioTile(String title, String path, bool isDark) {
    return Card(
      color: isDark ? AppColors.darkCardBg : Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.audio_file_rounded, color: AppColors.gold),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(path),
        trailing: OutlinedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitur upload audio baru via Supabase Storage')),
            );
          },
          icon: const Icon(Icons.upload_file_rounded, size: 16),
          label: const Text('Ganti Audio'),
        ),
      ),
    );
  }
}
