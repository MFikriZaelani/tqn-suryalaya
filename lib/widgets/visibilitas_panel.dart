import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/font_size_service.dart';
import '../services/theme_service.dart';

// ─── Public helper ────────────────────────────────────────────────────────────
/// Tampilkan bottom sheet Visibilitas & Ukuran Huruf.
/// Gunakan dari actions AppBar dengan tombol ⋮:
///
/// ```dart
/// IconButton(
///   icon: const Icon(Icons.more_vert),
///   onPressed: () => showVisibilitasPanel(context),
/// )
/// ```
void showVisibilitasPanel(
  BuildContext context, {
  bool showArabicToggle = true,
  bool showLatinToggle = true,
  bool showTranslationToggle = true,
  bool showArabicSlider = true,
  bool showLatinSlider = true,
  bool showTranslationSlider = false,
  String arabicLabel = 'Teks Arab',
  String latinLabel = 'Transliterasi Latin',
  String translationLabel = 'Terjemahan',
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _VisibilitasSheet(
      showArabicToggle: showArabicToggle,
      showLatinToggle: showLatinToggle,
      showTranslationToggle: showTranslationToggle,
      showArabicSlider: showArabicSlider,
      showLatinSlider: showLatinSlider,
      showTranslationSlider: showTranslationSlider,
      arabicLabel: arabicLabel,
      latinLabel: latinLabel,
      translationLabel: translationLabel,
    ),
  );
}

// ─── Bottom Sheet Widget ───────────────────────────────────────────────────────
class _VisibilitasSheet extends StatefulWidget {
  final bool showArabicToggle;
  final bool showLatinToggle;
  final bool showTranslationToggle;
  final bool showArabicSlider;
  final bool showLatinSlider;
  final bool showTranslationSlider;
  final String arabicLabel;
  final String latinLabel;
  final String translationLabel;

  const _VisibilitasSheet({
    required this.showArabicToggle,
    required this.showLatinToggle,
    required this.showTranslationToggle,
    required this.showArabicSlider,
    required this.showLatinSlider,
    required this.showTranslationSlider,
    required this.arabicLabel,
    required this.latinLabel,
    required this.translationLabel,
  });

  @override
  State<_VisibilitasSheet> createState() => _VisibilitasSheetState();
}

class _VisibilitasSheetState extends State<_VisibilitasSheet> {
  late FontSizeService _fs;

  @override
  void initState() {
    super.initState();
    _fs = FontSizeService();
    _fs.addListener(_onFsChanged);
  }

  void _onFsChanged() => setState(() {});

  @override
  void dispose() {
    _fs.removeListener(_onFsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService().isDarkMode(context);

    final hasToggles = widget.showArabicToggle ||
        widget.showLatinToggle ||
        widget.showTranslationToggle;
    final hasSliders = widget.showArabicSlider ||
        widget.showLatinSlider ||
        widget.showTranslationSlider;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : const Color(0xFFF7F9F8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 6),
            width: 42,
            height: 4.5,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          // Header Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Pengaturan Tampilan',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // ── Section: Visibilitas ────────────────────────────────
          if (hasToggles) ...[
            _SectionHeader(label: 'Visibilitas Teks', isDark: isDark),
            _CardSection(
              isDark: isDark,
              child: Column(
                children: [
                  if (widget.showArabicToggle)
                    _ToggleRow(
                      icon: Icons.menu_book_rounded,
                      iconColor: AppColors.primary,
                      label: widget.arabicLabel,
                      value: _fs.showArabic,
                      isDark: isDark,
                      onChanged: (v) => _fs.setShowArabic(v),
                    ),
                  if (widget.showArabicToggle &&
                      (widget.showLatinToggle || widget.showTranslationToggle))
                    Divider(
                      height: 14,
                      color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
                    ),
                  if (widget.showLatinToggle)
                    _ToggleRow(
                      icon: Icons.format_italic_rounded,
                      iconColor: const Color(0xFFE67E22),
                      label: widget.latinLabel,
                      value: _fs.showLatin,
                      isDark: isDark,
                      onChanged: (v) => _fs.setShowLatin(v),
                    ),
                  if (widget.showLatinToggle && widget.showTranslationToggle)
                    Divider(
                      height: 14,
                      color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
                    ),
                  if (widget.showTranslationToggle)
                    _ToggleRow(
                      icon: Icons.translate_rounded,
                      iconColor: const Color(0xFF2980B9),
                      label: widget.translationLabel,
                      value: _fs.showTranslation,
                      isDark: isDark,
                      onChanged: (v) => _fs.setShowTranslation(v),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],

          // ── Section: Ukuran Huruf ───────────────────────────────
          if (hasSliders) ...[
            _SectionHeader(label: 'Ukuran Huruf', isDark: isDark),
            _CardSection(
              isDark: isDark,
              child: Column(
                children: [
                  if (widget.showArabicSlider) ...[
                    _SliderRow(
                      label: 'Arab',
                      value: _fs.arabicSize,
                      min: 16,
                      max: 36,
                      isDark: isDark,
                      onChanged: _fs.setArabicSize,
                    ),
                    if (widget.showLatinSlider || widget.showTranslationSlider)
                      Divider(
                        height: 14,
                        color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
                      ),
                  ],
                  if (widget.showLatinSlider) ...[
                    _SliderRow(
                      label: 'Latin',
                      value: _fs.latinSize,
                      min: 11,
                      max: 24,
                      isDark: isDark,
                      onChanged: _fs.setLatinSize,
                    ),
                    if (widget.showTranslationSlider)
                      Divider(
                        height: 14,
                        color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
                      ),
                  ],
                  if (widget.showTranslationSlider) ...[
                    _SliderRow(
                      label: 'Terjemah',
                      value: _fs.translationSize,
                      min: 11,
                      max: 22,
                      isDark: isDark,
                      onChanged: _fs.setTranslationSize,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],

          // Safe area padding
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  final bool isDark;
  const _SectionHeader({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white60 : Colors.black54,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

// ─── Card Section wrapper ──────────────────────────────────────────────────────
class _CardSection extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _CardSection({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─── Toggle Row ────────────────────────────────────────────────────────────────
class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: isDark ? 0.2 : 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
        Transform.scale(
          scale: 0.85,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.primary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
        ),
      ],
    );
  }
}

// ─── Slider Row ────────────────────────────────────────────────────────────────
class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final bool isDark;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: isDark
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.primary.withValues(alpha: 0.18),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.1),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 26,
          child: Text(
            value.round().toString(),
            style: GoogleFonts.outfit(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.goldLight : AppColors.primary,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
