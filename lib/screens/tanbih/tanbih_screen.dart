import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../models/tanbih_model.dart';
import '../../services/json_service.dart';
import '../../services/font_size_service.dart';
import '../../services/theme_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/visibilitas_panel.dart';

class TanbihScreen extends StatefulWidget {
  const TanbihScreen({super.key});

  @override
  State<TanbihScreen> createState() => _TanbihScreenState();
}

class _TanbihScreenState extends State<TanbihScreen> {
  late Future<TanbihModel> _tanbihFuture;
  String _selectedLang = 'id'; // 'id' for Indonesian, 'su' for Sundanese

  @override
  void initState() {
    super.initState();
    _tanbihFuture = JsonService.loadTanbih();
  }

  @override
  Widget build(BuildContext context) {
    final fontService = FontSizeService();
    final themeService = ThemeService();

    return AnimatedBuilder(
      animation: Listenable.merge([fontService, themeService]),
      builder: (context, _) {
        final scale = fontService.fontScale;
        final isDark = themeService.isDarkMode(context);

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
          appBar: IslamicAppBar(
            title: 'Tanbih',
            subtitle: 'Wasiat Pangersa Abah Sepuh',
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
                tooltip: 'Pengaturan Visibilitas & Huruf',
                onPressed: () => showVisibilitasPanel(
                  context,
                  showArabicToggle: false,
                  showLatinToggle: false,
                  showTranslationToggle: false,
                  showArabicSlider: false,
                  showLatinSlider: true,
                  latinLabel: 'Ukuran Teks',
                ),
              ),
            ],
          ),
          body: FutureBuilder<TanbihModel>(
            future: _tanbihFuture,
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
                    child: Text(
                      'Gagal memuat teks Tanbih: ${snapshot.error}',
                      style: AppStyles.body(scale: scale).copyWith(
                        color: isDark ? Colors.white70 : AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              final tanbih = snapshot.data!;
              final currentVersi = tanbih.getVersi(_selectedLang);

              if (currentVersi == null) {
                return const Center(child: Text('Versi tidak ditemukan'));
              }

              return Column(
                children: [
                  // ── Clean Language Selector Header ────────────────────────
                  _buildLanguageSelector(scale, isDark),

                  // ── Content Stream ────────────────────────────────────────
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Compact Info Banner
                        _buildCompactMetadata(tanbih, scale, isDark),
                        const SizedBox(height: 12),

                        // Main Content Paragraphs
                        ...currentVersi.paragraf
                            .map((p) => _buildParagraphItem(p, scale, isDark)),

                        // Ranggeuyan Mutiara (if present)
                        if (currentVersi.ranggeuyanMutiara.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _buildMutiaraCard(
                              currentVersi.ranggeuyanMutiara, scale, isDark),
                        ],
                      ],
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

  Widget _buildLanguageSelector(double scale, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Bahasa:',
            style: GoogleFonts.outfit(
              fontSize: 13 * scale,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 36,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _buildLangOption('Bahasa Indonesia', 'id', _selectedLang == 'id', scale, isDark),
                  _buildLangOption('Basa Sunda', 'su', _selectedLang == 'su', scale, isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLangOption(
    String label,
    String code,
    bool isActive,
    double scale,
    bool isDark,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (!isActive) setState(() => _selectedLang = code);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive
                ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: isDark ? 0.35 : 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5 * scale,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive
                  ? Colors.white
                  : (isDark ? Colors.white60 : AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactMetadata(TanbihModel tanbih, double scale, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkGoldSurface.withValues(alpha: 0.5)
            : AppColors.goldSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? AppColors.darkGold.withValues(alpha: 0.5)
              : AppColors.gold.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.menu_book_rounded,
            color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
            size: 18 * scale,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${tanbih.tempatTanggal} • ${tanbih.penyampai}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12 * scale,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParagraphItem(TanbihParagraf p, double scale, bool isDark) {
    switch (p.tipe) {
      case 'pembuka':
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardBg : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: isDark ? AppColors.darkGold : AppColors.gold,
                width: 3.5,
              ),
            ),
          ),
          child: Text(
            p.teks ?? '',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14 * scale,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkGoldLight : AppColors.primaryDark,
              height: 1.6,
            ),
          ),
        );

      case 'kutipan_ayat':
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkPrimaryDark.withValues(alpha: 0.35)
                : AppColors.primarySurface,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                width: 3.5,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.rujukan != null) ...[
                Text(
                  p.rujukan!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkGoldLight : AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                '“${p.teks ?? ''}”',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5 * scale,
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );

      case 'kutipan_pepatah':
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkGoldSurface.withValues(alpha: 0.4)
                : AppColors.goldSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: isDark ? AppColors.darkGold : AppColors.gold,
                width: 3.5,
              ),
            ),
          ),
          child: Text(
            '“${p.teks ?? ''}”',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5 * scale,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
              height: 1.5,
            ),
          ),
        );

      case 'poin_list':
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(
            children: p.poin.map((poin) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBg : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkPrimary : AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${poin.no}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        poin.teks,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14 * scale,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );

      case 'penutup':
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkPrimaryDark.withValues(alpha: 0.35)
                : AppColors.primarySurface,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                width: 3.5,
              ),
            ),
          ),
          child: Text(
            p.teks ?? '',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14 * scale,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.primaryDark,
              height: 1.5,
            ),
          ),
        );

      case 'isi':
      default:
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardBg : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          child: Text(
            p.teks ?? '',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14 * scale,
              color: isDark ? Colors.white : AppColors.textPrimary,
              height: 1.55,
            ),
          ),
        );
    }
  }

  Widget _buildMutiaraCard(List<String> mutiaraList, double scale, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkGold : AppColors.gold.withValues(alpha: 0.6),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Ranggeuyan Mutiara (5 Nasihat)',
                style: GoogleFonts.outfit(
                  fontSize: 15 * scale,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...mutiaraList.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final text = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkGold : AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$idx',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5 * scale,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
