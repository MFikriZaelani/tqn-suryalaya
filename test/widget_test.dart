import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:doa_app/main.dart';
import 'package:doa_app/services/hijri_service.dart';
import 'package:doa_app/services/theme_service.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('App launches and displays home dashboard with reactive services', (WidgetTester tester) async {
    await tester.pumpWidget(const TqnSuryalayaApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('TQN SURYALAYA'), findsWidgets);
    expect(find.text('Tanbih'), findsWidgets);
    expect(find.text('Mengenal TQN Lebih Dekat'), findsWidgets);
    expect(find.text('Dzikir & Wiridan'), findsWidgets);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Kalender'), findsWidgets);
    expect(find.text('Setelan'), findsWidgets);

    // Test switching theme mode
    final themeService = ThemeService();
    themeService.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(themeService.themeMode, ThemeMode.dark);

    // Test changing Hijri offset reactively
    final hijriService = HijriService();
    hijriService.setManualOffset(1);
    await tester.pumpAndSettle();
    expect(hijriService.currentOffset, 1);

    // Reset offset
    hijriService.setManualOffset(0);
    themeService.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
  });
}
