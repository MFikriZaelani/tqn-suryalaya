import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppStyles {
  // Base Arabic Text Style (Amiri / Scheherazade New)
  static TextStyle arabicTitle({double scale = 1.0}) => GoogleFonts.amiri(
        fontSize: 26 * scale,
        fontWeight: FontWeight.bold,
        color: AppColors.textArabic,
        height: 1.8,
      );

  static TextStyle arabicBody({double scale = 1.0}) => GoogleFonts.amiri(
        fontSize: 22 * scale,
        fontWeight: FontWeight.w600,
        color: AppColors.textArabic,
        height: 2.0,
      );

  // Latin / Indonesian / Sundanese Typography
  static TextStyle headline({double scale = 1.0}) => GoogleFonts.outfit(
        fontSize: 22 * scale,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  static TextStyle subheadline({double scale = 1.0}) => GoogleFonts.outfit(
        fontSize: 16 * scale,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
        letterSpacing: 0.2,
      );

  static TextStyle body({double scale = 1.0, FontWeight weight = FontWeight.normal}) => GoogleFonts.plusJakartaSans(
        fontSize: 15 * scale,
        fontWeight: weight,
        color: AppColors.textPrimary,
        height: 1.6,
      );

  static TextStyle bodyMuted({double scale = 1.0}) => GoogleFonts.plusJakartaSans(
        fontSize: 14 * scale,
        fontWeight: FontWeight.normal,
        color: AppColors.textSecondary,
        height: 1.5,
      );

  static TextStyle transliteration({double scale = 1.0}) => GoogleFonts.plusJakartaSans(
        fontSize: 14.5 * scale,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
        color: AppColors.primaryDark,
        height: 1.5,
      );

  static TextStyle caption({double scale = 1.0}) => GoogleFonts.plusJakartaSans(
        fontSize: 12 * scale,
        color: AppColors.textMuted,
        height: 1.4,
      );
}
