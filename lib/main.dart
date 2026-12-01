import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'constants/app_colors.dart';
import 'services/theme_service.dart';
import 'services/supabase_service.dart';
import 'screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await initializeDateFormatting('id_ID', null);
  } catch (e) {
    debugPrint('Date formatting init error: $e');
  }

  // Inisialisasi Supabase & Pulihkan Sesi Pengguna
  try {
    await SupabaseService.initialize();
    SupabaseService().setupAuthListener();
    await SupabaseService().restoreSession();
  } catch (e) {
    debugPrint('Supabase init error: $e');
  }

  if (!kIsWeb) {
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (_) {}
  }

  runApp(const TqnSuryalayaApp());
}

class TqnSuryalayaApp extends StatelessWidget {
  const TqnSuryalayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();

    return AnimatedBuilder(
      animation: themeService,
      builder: (context, _) {
        final isDark = themeService.isDarkMode(context);

        if (!kIsWeb) {
          SystemChrome.setSystemUIOverlayStyle(
            SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              systemNavigationBarColor: isDark ? AppColors.darkCardBg : Colors.white,
              systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            ),
          );
        }

        return MaterialApp(
          title: 'TQN Suryalaya',
          debugShowCheckedModeBanner: false,
          themeMode: themeService.themeMode,
          // ── Light Theme ─────────────────────────────────────
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            primaryColor: AppColors.primary,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
              primary: AppColors.primary,
              secondary: AppColors.gold,
              surface: Colors.white,
              surfaceContainerLowest: Colors.white,
              surfaceContainerLow: AppColors.background,
            ),
            textTheme: GoogleFonts.plusJakartaSansTextTheme(
              ThemeData(brightness: Brightness.light).textTheme,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            dividerTheme: const DividerThemeData(
              color: AppColors.divider,
              thickness: 1,
              space: 1,
            ),
          ),

          // ── Dark Theme ──────────────────────────────────────
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            primaryColor: AppColors.darkPrimary,
            scaffoldBackgroundColor: AppColors.darkBackground,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.darkPrimary,
              brightness: Brightness.dark,
              primary: AppColors.darkPrimary,
              secondary: AppColors.darkGold,
              surface: AppColors.darkCardBg,
              surfaceContainerLowest: AppColors.darkCardBg,
              surfaceContainerLow: AppColors.darkBackground,
            ),
            textTheme: GoogleFonts.plusJakartaSansTextTheme(
              ThemeData(brightness: Brightness.dark).textTheme,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.darkPrimaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: AppColors.darkCardBg,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.darkBorder, width: 1),
              ),
            ),
            dividerTheme: const DividerThemeData(
              color: AppColors.darkDivider,
              thickness: 1,
              space: 1,
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
