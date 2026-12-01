import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../models/dzikir_khatam_model.dart';
import '../../services/json_service.dart';
import '../../services/font_size_service.dart';
import '../../services/theme_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/visibilitas_panel.dart';
import '../../widgets/audio_player_widget.dart';

class KhotamanScreen extends StatefulWidget {
  const KhotamanScreen({super.key});

  @override
  State<KhotamanScreen> createState() => _KhotamanScreenState();
}

class _KhotamanScreenState extends State<KhotamanScreen> {
  late Future<DzikirKhatamModel> _khatamFuture;
  bool _showAudioPlayer = true;

  @override
  void initState() {
    super.initState();
    _khatamFuture = JsonService.loadDzikirKhatam();
  }

  @override
  Widget build(BuildContext context) {
    final fontService = FontSizeService();
    final themeService = ThemeService();

    return AnimatedBuilder(
      animation: Listenable.merge([fontService, themeService]),
      builder: (context, _) {
        final isDark = themeService.isDarkMode(context);
        final showArabic = fontService.showArabic;
        final showLatin = fontService.showLatin;
        final showTranslation = fontService.showTranslation;
        final arabicSize = fontService.arabicSize;
        final latinSize = fontService.latinSize;
        final translationSize = fontService.translationSize;
        final scale = fontService.fontScale;

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
          appBar: IslamicAppBar(
            title: 'Khotaman',
            subtitle: 'Amalan Khotaman Mingguan TQN Suryalaya',
            actions: [
              IconButton(
                icon: Icon(
                  _showAudioPlayer ? Icons.headphones_rounded : Icons.headphones_outlined,
                  color: _showAudioPlayer ? AppColors.goldLight : Colors.white,
                ),
                tooltip: _showAudioPlayer ? 'Sembunyikan Audio' : 'Tampilkan Audio',
                onPressed: () => setState(() => _showAudioPlayer = !_showAudioPlayer),
              ),
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
                tooltip: 'Pengaturan Visibilitas & Huruf',
                onPressed: () => showVisibilitasPanel(
                  context,
                  showArabicToggle: true,
                  showLatinToggle: true,
                  showTranslationToggle: true,
                  showArabicSlider: true,
                  showLatinSlider: true,
                  showTranslationSlider: true,
                ),
              ),
            ],
          ),
          bottomNavigationBar: _showAudioPlayer
              ? AudioPlayerWidget(
                  assetPath: 'assets/data/dikir_khatam.mp3',
                  title: 'Audio Dzikir Khataman',
                  subtitle: 'TQN Pondok Pesantren Suryalaya',
                  isCard: false,
                  onClose: () => setState(() => _showAudioPlayer = false),
                )
              : null,
          body: FutureBuilder<DzikirKhatamModel>(
            future: _khatamFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(
                    color: isDark ? AppColors.darkGold : AppColors.primary,
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            size: 48, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(
                          'Gagal memuat data Dzikir Khataman',
                          style: AppStyles.headline(scale: scale).copyWith(
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          style: AppStyles.bodyMuted(scale: scale),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final khatam = snapshot.data!;

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                physics: const BouncingScrollPhysics(),
                children: [
                  // ── Header Card ──────────────────────────────────────
                  _buildHeaderCard(khatam, scale, isDark),

                  const SizedBox(height: 16),

                  // ── Bagian Khataman ──────────────────────────────────
                  ...khatam.bagian.map(
                    (bagian) => _buildBagianWidget(
                      bagian,
                      scale,
                      isDark,
                      showArabic,
                      showLatin,
                      showTranslation,
                      arabicSize,
                      latinSize,
                      translationSize,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(DzikirKhatamModel khatam, double scale, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.gold.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppColors.goldDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  khatam.judul,
                  style: GoogleFonts.outfit(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkGoldLight : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            khatam.keterangan,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5 * scale,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBagianWidget(
    DzikirKhatamBagian bagian,
    double scale,
    bool isDark,
    bool showArabic,
    bool showLatin,
    bool showTranslation,
    double arabicSize,
    double latinSize,
    double translationSize,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title Header
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${bagian.no}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    bagian.judul,
                    style: GoogleFonts.outfit(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.primaryDark,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Items inside this section
          ...bagian.item.map(
            (item) => _buildItemCard(
              item,
              scale,
              isDark,
              showArabic,
              showLatin,
              showTranslation,
              arabicSize,
              latinSize,
              translationSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(
    DzikirKhatamItem item,
    double scale,
    bool isDark,
    bool showArabic,
    bool showLatin,
    bool showTranslation,
    double arabicSize,
    double latinSize,
    double translationSize,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Item Top Row: Name and Repetition Badge
          if (item.pengulangan != null && item.pengulangan!.length <= 10) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    item.nama,
                    style: GoogleFonts.outfit(
                      fontSize: 15 * scale,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkGoldLight : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppColors.darkGold : AppColors.gold,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    item.pengulangan!,
                    style: TextStyle(
                      fontSize: 11.5 * scale,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Text(
              item.nama,
              style: GoogleFonts.outfit(
                fontSize: 15 * scale,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkGoldLight : AppColors.primary,
              ),
            ),
            if (item.pengulangan != null) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? AppColors.darkGold : AppColors.gold,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.repeat_rounded,
                        size: 13 * scale,
                        color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          item.pengulangan!,
                          style: TextStyle(
                            fontSize: 11.5 * scale,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],

          const SizedBox(height: 12),

          // Arabic Text
          if (showArabic && item.arab.isNotEmpty) ...[
            Text(
              item.arab,
              style: GoogleFonts.amiri(
                fontSize: arabicSize * scale,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextArabic : AppColors.textArabic,
                height: 2.1,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 10),
          ],

          // Latin Transliteration
          if (showLatin && item.latin.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : AppColors.primarySurface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.latin,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: latinSize * scale,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.darkGoldLight : AppColors.primaryDark,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Indonesian Translation
          if (showTranslation && item.terjemahan.isNotEmpty) ...[
            Text(
              item.terjemahan,
              style: GoogleFonts.plusJakartaSans(
                fontSize: translationSize * scale,
                color: isDark ? Colors.white70 : AppColors.textPrimary,
                height: 1.55,
              ),
            ),
          ],

          // Optional Note/Catatan
          if (item.catatan != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14 * scale,
                  color: isDark ? AppColors.darkGold : AppColors.goldDark,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.catatan!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12 * scale,
                      fontStyle: FontStyle.italic,
                      color: isDark ? Colors.white60 : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
