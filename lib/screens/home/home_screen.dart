import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../services/hijri_service.dart';
import '../../services/font_size_service.dart';
import '../../services/supabase_service.dart';
import '../../services/theme_service.dart';
import '../auth/login_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../tanbih/tanbih_screen.dart';
import '../silsilah/silsilah_screen.dart';
import '../kalender/kalender_screen.dart';
import '../placeholders/mengenal_tqn_screen.dart';
import '../placeholders/dzikir_wiridan_screen.dart';
import '../placeholders/tawasul_screen.dart';
import '../placeholders/khotaman_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerAnim;
  late Animation<double> _headerFade;
  late ScrollController _scrollController;
  bool _isCollapsed = false;

  static const double _expandedHeight = 215.0;

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    _headerFade =
        CurvedAnimation(parent: _headerAnim, curve: Curves.easeOut);
    _headerAnim.forward();

    _scrollController = ScrollController();
    _scrollController.addListener(() {
      final collapsed = _scrollController.hasClients &&
          _scrollController.offset > (_expandedHeight - kToolbarHeight);
      if (collapsed != _isCollapsed) {
        setState(() => _isCollapsed = collapsed);
      }
    });
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontService = FontSizeService();
    final hijriService = HijriService();
    final themeService = ThemeService();
    final supabase = SupabaseService();

    return AnimatedBuilder(
      animation: Listenable.merge([fontService, hijriService, themeService, supabase]),
      builder: (context, _) {
        final scale = fontService.fontScale;
        final isDark = themeService.isDarkMode(context);
        final todayHijri = HijriService.getHijriFromDate(DateTime.now());
        final nextManaqiban = HijriService.getNextManaqibanInfo();

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
          body: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Header SliverAppBar ─────────────────────────────
              SliverAppBar(
                expandedHeight: _expandedHeight,
                floating: false,
                pinned: true,
                snap: false,
                backgroundColor: isDark ? AppColors.darkPrimaryDark : AppColors.primary,
                elevation: 0,
                scrolledUnderElevation: 0,
                // ─── Fixed collapsed title: hanya muncul saat collapse ───
                title: AnimatedOpacity(
                  opacity: _isCollapsed ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldLight.withValues(alpha: 0.8),
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.asset(
                            'assets/images/app_logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.mosque,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'TQN SURYALAYA',
                            style: GoogleFonts.outfit(
                              fontSize: 13 * scale,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: AppColors.goldLight,
                            ),
                          ),
                          Text(
                            'Pondok Pesantren Suryalaya',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10 * scale,
                              color: Colors.white.withValues(alpha: 0.75),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: FadeTransition(
                    opacity: _headerFade,
                    child: _buildHeader(scale, todayHijri, isDark),
                  ),
                ),
              ),

              // ── Body ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner Live Streaming (dari Supabase)
                      _buildLiveStreamingBanner(scale, isDark),

                      // Banner Jadwal Sebelasan
                      _buildManaqibanBanner(context, todayHijri,
                          nextManaqiban, scale, isDark),
                      const SizedBox(height: 22),

                      // Grid 6 Ikon Menu Utama (2 baris x 3 kolom)
                      _buildSectionLabel('Menu Utama', scale, isDark),
                      const SizedBox(height: 12),
                      _buildMenuGrid(context, scale, isDark),
                      const SizedBox(height: 24),

                      // Artikel Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSectionLabel('Mengenal TQN Lebih Dekat', scale, isDark),
                          GestureDetector(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const MengenalTqnScreen())),
                            child: Row(
                              children: [
                                Text(
                                  'Lihat semua',
                                  style: AppStyles.caption(scale: scale)
                                      .copyWith(
                                          color: isDark ? AppColors.darkGold : AppColors.primary,
                                          fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 3),
                                Icon(Icons.arrow_forward_ios_rounded,
                                    size: 11,
                                    color: isDark ? AppColors.darkGold : AppColors.primary),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Geser kartu untuk membaca bab & riwayat tokoh',
                        style: AppStyles.caption(scale: scale)
                            .copyWith(color: isDark ? AppColors.darkTextMuted : AppColors.textMuted),
                      ),
                      const SizedBox(height: 12),

                      // Card Slider "Mengenal TQN Lebih Dekat" dengan Dots Indicator
                      _MengenalTqnCardSlider(scale: scale, isDark: isDark),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Header content ──────────────────────────────────────────
  Widget _buildHeader(double scale, dynamic todayHijri, bool isDark) {
    final supabase = SupabaseService();
    return Stack(
      fit: StackFit.expand,
      children: [
        // Base dark green background
        Container(
          color: isDark ? AppColors.darkPrimaryDark : const Color(0xFF042218),
        ),
        // Mosque photo / artwork (masjid.png)
        Positioned.fill(
          child: Image.asset(
            'assets/images/masjid.png',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (_, __, ___) => const SizedBox(),
          ),
        ),
        // Horizontal gradient overlay: rich dark green on left, subtle on right
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: const [0.0, 0.40, 0.68, 1.0],
                colors: [
                  (isDark ? AppColors.darkPrimaryDark : const Color(0xFF052B1E))
                      .withValues(alpha: 0.98),
                  (isDark ? AppColors.darkPrimaryDark : const Color(0xFF052B1E))
                      .withValues(alpha: 0.88),
                  (isDark ? AppColors.darkPrimaryDark : const Color(0xFF063324))
                      .withValues(alpha: 0.35),
                  (isDark ? AppColors.darkPrimaryDark : const Color(0xFF063324))
                      .withValues(alpha: 0.08),
                ],
              ),
            ),
          ),
        ),
        // Vertical gradient overlay: smooth transition from top and into body background at bottom
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.55, 1.0],
                colors: [
                  (isDark ? AppColors.darkPrimaryDark : const Color(0xFF052B1E))
                      .withValues(alpha: 0.45),
                  Colors.transparent,
                  isDark ? AppColors.darkBackground : AppColors.background,
                ],
              ),
            ),
          ),
        ),
        // Content
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo, App Title & Profile / Login Button Row
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldLight, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.mosque,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TQN SURYALAYA',
                          style: GoogleFonts.outfit(
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: AppColors.goldLight,
                          ),
                        ),
                        Text(
                          'Pondok Pesantren Suryalaya',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5 * scale,
                            color: Colors.white.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Tombol Akun / Masuk / Profil
                    if (supabase.isLoggedIn)
                      InkWell(
                        onTap: () => _showProfileModal(context, supabase, isDark),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.goldLight.withValues(alpha: 0.6),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.account_circle_rounded, color: AppColors.goldLight, size: 16),
                              const SizedBox(width: 5),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 80),
                                child: Text(
                                  supabase.currentProfile?['full_name'] ?? 'Akun',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.goldLight, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.login_rounded, color: AppColors.goldLight, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                'Masuk',
                                style: GoogleFonts.plusJakartaSans(
                                  color: AppColors.goldLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                // Salam
                Text(
                  'Assalamu\'alaikum Wr. Wb. 🌿',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5 * scale,
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  supabase.greetingDisplayName,
                  style: GoogleFonts.outfit(
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                // Tanggal Hijri Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.35)
                        : const Color(0xFF031B13).withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.65),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.event_available_rounded,
                          size: 13, color: AppColors.goldLight),
                      const SizedBox(width: 6),
                      Text(
                        HijriService.formatHijriFull(todayHijri),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11 * scale,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── Modal Profil & Logout ────────────────────────────────────
  void _showProfileModal(BuildContext context, SupabaseService supabase, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final profile = supabase.currentProfile;
        final name = profile?['full_name'] ?? 'Ikhwan Suryalaya';
        final email = profile?['email'] ?? '';
        final role = supabase.isAdmin ? 'Admin Pondok' : 'Jamaah';

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                CircleAvatar(
                  radius: 30,
                  backgroundColor: supabase.isAdmin ? AppColors.gold : AppColors.primary,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'I',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: supabase.isAdmin
                        ? (isDark ? AppColors.darkGoldSurface : AppColors.goldSurface)
                        : AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    role,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: supabase.isAdmin ? AppColors.goldDark : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (supabase.isAdmin) ...[
                  ListTile(
                    leading: Icon(
                      Icons.admin_panel_settings_rounded,
                      color: isDark ? AppColors.darkGold : AppColors.primary,
                    ),
                    title: const Text(
                      'Buka Dashboard Admin',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('Kelola live streaming, artikel, kalender'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: (isDark ? AppColors.darkGold : AppColors.primary).withValues(alpha: 0.3),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                  title: const Text(
                    'Keluar dari Akun (Logout)',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.3)),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await supabase.signOut();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Anda telah keluar dari akun.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Banner Live Streaming ────────────────────────────────────
  Widget _buildLiveStreamingBanner(double scale, bool isDark) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: SupabaseService().fetchLiveStreams(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final stream = snapshot.data!.first;
        final isLive = stream['status'] == 'live';
        final url = stream['youtube_url'] ?? 'https://youtube.com';

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isLive
                  ? [const Color(0xFF8B1E1E), const Color(0xFF5A1010)]
                  : (isDark
                      ? [const Color(0xFF1E2F25), const Color(0xFF14201A)]
                      : [AppColors.primaryDark, AppColors.primary]),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isLive ? Colors.redAccent : AppColors.gold.withValues(alpha: 0.5),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: (isLive ? Colors.red : AppColors.primary).withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isLive ? Icons.sensors_rounded : Icons.live_tv_rounded,
                        color: isLive ? Colors.redAccent.shade100 : AppColors.goldLight,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isLive ? Colors.red : AppColors.gold,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isLive ? 'SEDANG LIVE' : 'SIARAN MENDATANG',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'YouTube Pontren Suryalaya',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            stream['title'] ?? 'Siaran Langsung Pontren Suryalaya',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 28),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── Banner Sebelasan ─────────────────────────────────────────
  Widget _buildManaqibanBanner(
    BuildContext context,
    dynamic todayHijri,
    dynamic nextManaqiban,
    double scale,
    bool isDark,
  ) {
    final isToday = nextManaqiban.isToday as bool;
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const KalenderScreen())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? (isToday ? AppColors.darkGold : AppColors.darkBorder)
                : (isToday ? AppColors.gold : AppColors.border),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0x20000000) : const Color(0x06000000),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isDark
                    ? (isToday ? AppColors.darkGoldSurface : AppColors.darkPrimarySurface)
                    : (isToday ? AppColors.goldSurface : AppColors.primarySurface),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? (isToday
                          ? AppColors.darkGold.withValues(alpha: 0.4)
                          : AppColors.darkPrimary.withValues(alpha: 0.3))
                      : (isToday
                          ? AppColors.gold.withValues(alpha: 0.4)
                          : AppColors.primary.withValues(alpha: 0.2)),
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.calendar_month_rounded,
                color: isDark
                    ? (isToday ? AppColors.darkGold : AppColors.darkTextArabic)
                    : (isToday ? AppColors.goldDark : AppColors.primary),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: isDark
                              ? (isToday ? AppColors.darkGold : AppColors.darkPrimarySurface)
                              : (isToday ? AppColors.gold : AppColors.primarySurface),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          nextManaqiban.isShifted == true ? '12 Hijriah' : '11 Hijriah',
                          style: TextStyle(
                              fontSize: 10 * scale,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? (isToday ? Colors.black : AppColors.darkGoldLight)
                                  : (isToday ? Colors.white : AppColors.primary)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        nextManaqiban.isShifted == true ? 'Jadwal Manaqiban (Sabtu)' : 'Jadwal Sebelasan',
                        style: GoogleFonts.outfit(
                          fontSize: 12.5 * scale,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isToday
                        ? '🎉 Hari Ini Pelaksanaan Manaqiban!'
                        : '${nextManaqiban.daysRemaining} hari lagi menuju Manaqiban',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5 * scale,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? (isToday ? AppColors.darkGoldLight : AppColors.darkTextPrimary)
                          : (isToday ? AppColors.goldDark : AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    HijriService.formatHijriFull(nextManaqiban.hijriDate),
                    style: AppStyles.caption(scale: scale).copyWith(
                      color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Grid 6 Ikon Disusun 2 Baris Rapi (3 Kolom x 2 Baris) ────
  Widget _buildMenuGrid(BuildContext context, double scale, bool isDark) {
    final items = [
      _MenuItem(
        label: 'Dzikir & Wiridan',
        icon: Icons.nights_stay_rounded,
        isReady: true,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const DzikirWiridanScreen())),
      ),
      _MenuItem(
        label: 'Tawasul',
        icon: Icons.pan_tool_alt_rounded,
        isReady: true,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TawasulScreen())),
      ),
      _MenuItem(
        label: 'Khataman',
        icon: Icons.auto_stories_rounded,
        isReady: true,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const KhotamanScreen())),
      ),
      _MenuItem(
        label: 'Tanbih',
        icon: Icons.description_rounded,
        isReady: true,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TanbihScreen())),
      ),
      _MenuItem(
        label: 'Manaqib',
        icon: Icons.menu_book_rounded,
        isReady: true,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const MengenalTqnScreen(initialTab: 4))),
      ),
      _MenuItem(
        label: 'Silsilah Mursyid',
        icon: Icons.account_tree_rounded,
        isReady: true,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const SilsilahScreen())),
      ),
    ];

    return Column(
      children: [
        // Baris 1 (Dzikir Wiridan, Tawasul, Khataman)
        Row(
          children: [
            Expanded(child: _MenuGridBox(item: items[0], scale: scale, isDark: isDark)),
            const SizedBox(width: 10),
            Expanded(child: _MenuGridBox(item: items[1], scale: scale, isDark: isDark)),
            const SizedBox(width: 10),
            Expanded(child: _MenuGridBox(item: items[2], scale: scale, isDark: isDark)),
          ],
        ),
        const SizedBox(height: 10),
        // Baris 2 (Tanbih, Wakil Talkin, Silsilah)
        Row(
          children: [
            Expanded(child: _MenuGridBox(item: items[3], scale: scale, isDark: isDark)),
            const SizedBox(width: 10),
            Expanded(child: _MenuGridBox(item: items[4], scale: scale, isDark: isDark)),
            const SizedBox(width: 10),
            Expanded(child: _MenuGridBox(item: items[5], scale: scale, isDark: isDark)),
          ],
        ),
      ],
    );
  }

  // ─── Label Section ────────────────────────────────────────────
  Widget _buildSectionLabel(String title, double scale, bool isDark) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
              color: isDark ? AppColors.darkGold : AppColors.primary,
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 16 * scale,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Menu Grid Box (Kotak Ikon Berlatar Konsisten untuk Lansia)
// ═══════════════════════════════════════════════════════════════
class _MenuItem {
  final String label;
  final IconData icon;
  final bool isReady;
  final VoidCallback onTap;

  _MenuItem({
    required this.label,
    required this.icon,
    required this.isReady,
    required this.onTap,
  });
}

class _MenuGridBox extends StatelessWidget {
  final _MenuItem item;
  final double scale;
  final bool isDark;

  const _MenuGridBox({required this.item, required this.scale, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 102,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? (item.isReady ? AppColors.darkBorder : AppColors.darkBorder.withValues(alpha: 0.5))
                : (item.isReady ? AppColors.border : AppColors.border.withValues(alpha: 0.6)),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0x20000000) : const Color(0x06000000),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark
                        ? (item.isReady ? AppColors.darkPrimarySurface : AppColors.darkSurfaceMuted)
                        : (item.isReady ? AppColors.primarySurface : AppColors.surfaceMuted),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    item.icon,
                    size: 24,
                    color: isDark
                        ? (item.isReady ? AppColors.darkTextArabic : AppColors.darkTextMuted)
                        : (item.isReady ? AppColors.primary : AppColors.textMuted),
                  ),
                ),
                if (!item.isReady)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: isDark ? AppColors.darkCardBg : Colors.white, width: 1.5),
                      ),
                      child: const Icon(Icons.lock_rounded,
                          size: 8, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              item.label,
              style: GoogleFonts.outfit(
                fontSize: 11.5 * scale,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? (item.isReady ? AppColors.darkTextPrimary : AppColors.darkTextMuted)
                    : (item.isReady ? AppColors.textPrimary : AppColors.textMuted),
                height: 1.15,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Slider Kartu Artikel "Mengenal TQN Lebih Dekat" dengan Dots
// ═══════════════════════════════════════════════════════════════
class _MengenalTqnCardSlider extends StatefulWidget {
  final double scale;
  final bool isDark;
  const _MengenalTqnCardSlider({required this.scale, required this.isDark});

  @override
  State<_MengenalTqnCardSlider> createState() => _MengenalTqnCardSliderState();
}

class _MengenalTqnCardSliderState extends State<_MengenalTqnCardSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_SliderItem> _slides = [
    _SliderItem(
      judul: 'Mengenal TQN lebih dekat',
      deskripsi: 'Sejarah, silsilah, dan riwayat Pondok Pesantren Suryalaya',
      coverPath: 'assets/images/mengenal_tqn/suryalaya_tempo_dulu.jpg',
      kategori: 'Mengenal TQN',
      destination: const MengenalTqnScreen(initialTab: 0),
    ),
    _SliderItem(
      judul: 'Pangersa Abah Sepuh',
      deskripsi: 'Syaikh Abdullah Mubarok bin Nur Muhammad (1836 - 1956 M)',
      coverPath: 'assets/images/mengenal_tqn/abah_sepuh.jpg',
      kategori: 'Riwayat Tokoh',
      destination: const MengenalTqnScreen(initialTab: 2, initialTokoh: 'abah_sepuh'),
    ),
    _SliderItem(
      judul: 'Pangersa Abah Anom',
      deskripsi: 'KH. Ahmad Shohibulwafa Tajul Arifin (1915 - 2011 M)',
      coverPath: 'assets/images/mengenal_tqn/abah_anom.jpg',
      kategori: 'Riwayat Tokoh',
      destination: const MengenalTqnScreen(initialTab: 2, initialTokoh: 'abah_anom'),
    ),
    _SliderItem(
      judul: 'Sejarah Pesantren Suryalaya',
      deskripsi: 'Dirintis 7 Rajab 1323 H (5 September 1905 M) di Dusun Godebag',
      coverPath: 'assets/images/mengenal_tqn/masjid_nurul_asror.jpg',
      kategori: 'Sejarah Pesantren',
      destination: const MengenalTqnScreen(initialTab: 1),
    ),
    _SliderItem(
      judul: 'Daftar Wakil Talqin Suryalaya',
      deskripsi: 'Para ulama pembimbing talqin dzikir di Nusantara & mancanegara',
      coverPath: 'assets/images/mengenal_tqn/ziarah_makam.jpg',
      kategori: 'Wakil Talqin',
      destination: const MengenalTqnScreen(initialTab: 3),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // PageView Banner
        SizedBox(
          height: 230,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (idx) {
              setState(() => _currentPage = idx);
            },
            itemBuilder: (context, i) {
              final slide = _slides[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => slide.destination),
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: widget.isDark ? AppColors.darkCardBg : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.isDark ? AppColors.darkBorder : AppColors.border,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.isDark ? const Color(0x20000000) : const Color(0x06000000),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header image
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                        child: Stack(
                          children: [
                            Image.asset(
                              slide.coverPath,
                              width: double.infinity,
                              height: 125,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: double.infinity,
                                height: 125,
                                color: widget.isDark ? AppColors.darkPrimarySurface : AppColors.primarySurface,
                                child: Center(
                                  child: Icon(Icons.menu_book_rounded,
                                      size: 40,
                                      color: widget.isDark ? AppColors.darkGold : AppColors.primary),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: (widget.isDark ? AppColors.darkPrimaryDark : AppColors.primary)
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.goldLight.withValues(alpha: 0.5),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  slide.kategori,
                                  style: GoogleFonts.outfit(
                                    fontSize: 10 * widget.scale,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Text Content (Persis contoh gambar)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                slide.judul,
                                style: GoogleFonts.outfit(
                                  fontSize: 15.5 * widget.scale,
                                  fontWeight: FontWeight.bold,
                                  color: widget.isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                slide.deskripsi,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12 * widget.scale,
                                  color: widget.isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                  height: 1.35,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isSelected = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isSelected ? 8 : 6,
              height: isSelected ? 8 : 6,
              decoration: BoxDecoration(
                color: isSelected
                    ? (widget.isDark ? AppColors.darkGold : const Color(0xFF2C2C2A))
                    : (widget.isDark ? AppColors.darkSurfaceMuted : const Color(0xFFD1D5DB)),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _SliderItem {
  final String judul;
  final String deskripsi;
  final String coverPath;
  final String kategori;
  final Widget destination;

  _SliderItem({
    required this.judul,
    required this.deskripsi,
    required this.coverPath,
    required this.kategori,
    required this.destination,
  });
}
