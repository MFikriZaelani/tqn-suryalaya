import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../models/tawasul_model.dart';
import '../../services/json_service.dart';
import '../../services/font_size_service.dart';
import '../../services/theme_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/visibilitas_panel.dart';

class TawasulScreen extends StatefulWidget {
  const TawasulScreen({super.key});

  @override
  State<TawasulScreen> createState() => _TawasulScreenState();
}

class _TawasulScreenState extends State<TawasulScreen> {
  late Future<TawasulModel> _tawasulFuture;

  @override
  void initState() {
    super.initState();
    _tawasulFuture = JsonService.loadTawasul();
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
            title: 'Tawasul',
            subtitle: 'Hadhoroh & Tawasul TQN Suryalaya',
            actions: [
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
          body: FutureBuilder<TawasulModel>(
            future: _tawasulFuture,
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
                          'Gagal memuat data Tawasul',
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

              final tawasul = snapshot.data!;

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                physics: const BouncingScrollPhysics(),
                children: [
                  // ── Header Card & Dalil ────────────────────────────────
                  _buildHeaderCard(tawasul, scale, isDark),

                  const SizedBox(height: 16),

                  // ── List of Tawasul Items ──────────────────────────────
                  ...tawasul.urutan.map(
                    (item) => _buildTawasulItemCard(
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
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(TawasulModel tawasul, double scale, bool isDark) {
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
                  Icons.menu_book_rounded,
                  color: AppColors.goldDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tawasul.judul,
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
            tawasul.keterangan,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5 * scale,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (tawasul.dalilPembuka != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkPrimaryDark.withValues(alpha: 0.4)
                    : AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(
                    color: isDark ? AppColors.darkGold : AppColors.primary,
                    width: 3.5,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tawasul.dalilPembuka!.rujukan,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkGoldLight : AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '“${tawasul.dalilPembuka!.teks}”',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13 * scale,
                      fontStyle: FontStyle.italic,
                      color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTawasulItemCard(
    TawasulItem item,
    double scale,
    bool isDark,
    bool showArabic,
    bool showLatin,
    bool showTranslation,
    double arabicSize,
    double latinSize,
    double translationSize,
  ) {
    Color getCategoryColor(String cat) {
      switch (cat.toLowerCase()) {
        case 'surat':
          return const Color(0xFF2E7D32);
        case 'shalawat':
          return const Color(0xFFD97706);
        case 'dzikir_penutup':
          return const Color(0xFF0284C7);
        case 'tawasul':
        default:
          return isDark ? AppColors.darkPrimary : AppColors.primary;
      }
    }

    String getCategoryLabel(String cat) {
      switch (cat.toLowerCase()) {
        case 'surat':
          return 'Surat';
        case 'shalawat':
          return 'Shalawat';
        case 'dzikir_penutup':
          return 'Dzikir Penutup';
        case 'tawasul':
        default:
          return 'Tawasul';
      }
    }

    final catColor = getCategoryColor(item.kategori);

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
          // Header Row: Number + Category Badge + Title + Repetition Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circle Number
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${item.no}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Category Chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  getCategoryLabel(item.kategori),
                  style: TextStyle(
                    fontSize: 11 * scale,
                    fontWeight: FontWeight.bold,
                    color: catColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Title
              Expanded(
                child: Text(
                  item.judul,
                  style: GoogleFonts.outfit(
                    fontSize: 14.5 * scale,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),

              // Repetition Badge
              if (item.pengulangan != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                      fontSize: 11 * scale,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                    ),
                  ),
                ),
              ],
            ],
          ),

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
