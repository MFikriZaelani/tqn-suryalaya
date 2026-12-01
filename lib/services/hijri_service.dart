import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ManaqibanInfo {
  final DateTime masehiDate;
  final HijriCalendar hijriDate;
  final int daysRemaining;
  final bool isToday;
  final bool isShifted;

  ManaqibanInfo({
    required this.masehiDate,
    required this.hijriDate,
    required this.daysRemaining,
    required this.isToday,
    this.isShifted = false,
  });
}

class HijriService extends ChangeNotifier {
  static final HijriService _instance = HijriService._internal();
  factory HijriService() => _instance;
  HijriService._internal() {
    _loadSettingsForActiveUser();
  }

  String _activeUserKey = 'guest';
  String get activeUserKey => _activeUserKey;

  // Manual offset adjustment (+/- days)
  static int manualDayOffset = 0;
  int get currentOffset => manualDayOffset;

  // Notification settings for Sebelasan (11 Hijri)
  bool _notifikasiSebelasan = true;
  bool _notifikasiHMin1 = true;

  bool get notifikasiSebelasan => _notifikasiSebelasan;
  bool get notifikasiHMin1 => _notifikasiHMin1;

  /// Mengganti pengguna aktif (saat login, restore session, atau logout)
  Future<void> switchUser(String? userKey) async {
    final cleanKey = (userKey == null || userKey.trim().isEmpty)
        ? 'guest'
        : userKey.trim().toLowerCase();

    _activeUserKey = cleanKey;
    await _loadSettingsForActiveUser();
  }

  Future<void> _loadSettingsForActiveUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keyOffset = 'calendar_offset_$_activeUserKey';
      final keyNotifSebelasan = 'calendar_notif_sebelasan_$_activeUserKey';
      final keyNotifHMin1 = 'calendar_notif_hmin1_$_activeUserKey';

      // Default untuk akun baru / guest adalah 0 (default astronomis tanpa offset)
      manualDayOffset = prefs.getInt(keyOffset) ?? 0;
      _notifikasiSebelasan = prefs.getBool(keyNotifSebelasan) ?? true;
      _notifikasiHMin1 = prefs.getBool(keyNotifHMin1) ?? true;
      notifyListeners();
    } catch (e) {
      debugPrint('[HijriService] Error load settings for user $_activeUserKey: $e');
    }
  }

  Future<void> setManualOffset(int offset) async {
    if (manualDayOffset != offset) {
      manualDayOffset = offset;
      notifyListeners();

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('calendar_offset_$_activeUserKey', offset);
      } catch (e) {
        debugPrint('[HijriService] Error save offset for user $_activeUserKey: $e');
      }
    }
  }

  Future<void> setNotifikasiSebelasan(bool value) async {
    if (_notifikasiSebelasan != value) {
      _notifikasiSebelasan = value;
      notifyListeners();

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('calendar_notif_sebelasan_$_activeUserKey', value);
      } catch (e) {
        debugPrint('[HijriService] Error save notif sebelasan for user $_activeUserKey: $e');
      }
    }
  }

  Future<void> setNotifikasiHMin1(bool value) async {
    if (_notifikasiHMin1 != value) {
      _notifikasiHMin1 = value;
      notifyListeners();

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('calendar_notif_hmin1_$_activeUserKey', value);
      } catch (e) {
        debugPrint('[HijriService] Error save notif H-1 for user $_activeUserKey: $e');
      }
    }
  }

  /// Sinkronisasi pengaturan kalender untuk user saat login
  Future<void> syncUserCalendar(String? userId, {Map<String, dynamic>? settings}) async {
    await switchUser(userId);
    if (settings != null) {
      if (settings.containsKey('day_offset')) {
        await setManualOffset((settings['day_offset'] as num).toInt());
      }
      if (settings.containsKey('notif_sebelasan')) {
        await setNotifikasiSebelasan(settings['notif_sebelasan'] == true);
      }
      if (settings.containsKey('notif_hmin1')) {
        await setNotifikasiHMin1(settings['notif_hmin1'] == true);
      }
    }
  }

  // Indonesian Hijri month names
  static const List<String> hijriMonthNamesIndonesian = [
    '',
    'Muharram',
    'Safar',
    'Rabi\'ul Awwal',
    'Rabi\'uts Tsani',
    'Jumadil Ula',
    'Jumadil Akhirah',
    'Rajab',
    'Sya\'ban',
    'Ramadhan',
    'Syawwal',
    'Dzulqa\'dah',
    'Dzulhijjah',
  ];

  static String getMonthName(int month) {
    if (month >= 1 && month <= 12) {
      return hijriMonthNamesIndonesian[month];
    }
    return '';
  }

  /// Convert standard DateTime to HijriCalendar taking manual offset into account
  static HijriCalendar getHijriFromDate(DateTime date) {
    final adjustedDate = date.add(Duration(days: manualDayOffset));
    return HijriCalendar.fromDate(adjustedDate);
  }

  /// Memeriksa apakah tanggal masehi tertentu merupakan hari pelaksanaan Manaqiban.
  /// Aturan baku TQN Pondok Pesantren Suryalaya:
  /// - Manaqiban dilaksanakan setiap tanggal 11 Hijriah.
  /// - Logika Khusus: Jika tanggal 11 Hijriah jatuh pada hari JUMAT, maka amaliah
  ///   Manaqiban dipindahkan ke tanggal 12 Hijriah yaitu hari SABTU.
  static bool isManaqibanDate(DateTime date) {
    final hijri = getHijriFromDate(date);

    // Kasus 1: Tanggal 11 Hijriah
    if (hijri.hDay == 11) {
      // Jika jatuh pada hari Jumat, dipindahkan ke Sabtu (maka hari Jumat bukan manaqiban)
      return date.weekday != DateTime.friday;
    }

    // Kasus 2: Tanggal 12 Hijriah
    if (hijri.hDay == 12) {
      // Hanya manaqiban jika hari ini adalah Sabtu (pengalihan dari hari Jumat kemarin)
      return date.weekday == DateTime.saturday;
    }

    return false;
  }

  /// Apakah tanggal ini adalah hari pelaksanaan Manaqiban hasil pengalihan (Sabtu 12 Hijriah)
  static bool isShiftedManaqiban(DateTime date) {
    final hijri = getHijriFromDate(date);
    return hijri.hDay == 12 && date.weekday == DateTime.saturday;
  }

  /// Apakah tanggal ini adalah hari Jumat 11 Hijriah yang amaliahnya dialihkan ke hari Sabtu
  static bool isShiftedFromFriday(DateTime date) {
    final hijri = getHijriFromDate(date);
    return hijri.hDay == 11 && date.weekday == DateTime.friday;
  }

  /// Format tanggal hijriah ke string bahasa Indonesia lengkap
  static String formatHijriFull(HijriCalendar hijri) {
    return '${hijri.hDay} ${getMonthName(hijri.hMonth)} ${hijri.hYear} H';
  }

  /// Format ringkas: "11 Sya'ban 1445 H"
  static String formatHijriShort(HijriCalendar hijri) {
    return '${hijri.hDay} ${getMonthName(hijri.hMonth)} ${hijri.hYear} H';
  }

  /// Mendapatkan informasi manaqiban terdekat (hari H atau mendatang)
  static ManaqibanInfo getNextManaqibanInfo() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Cek apakah hari ini manaqiban
    if (isManaqibanDate(today)) {
      final hijri = getHijriFromDate(today);
      return ManaqibanInfo(
        masehiDate: today,
        hijriDate: hijri,
        daysRemaining: 0,
        isToday: true,
        isShifted: hijri.hDay == 12,
      );
    }

    // Cari hari manaqiban berikutnya (maks 40 hari ke depan)
    for (int i = 1; i <= 40; i++) {
      final checkDate = today.add(Duration(days: i));
      if (isManaqibanDate(checkDate)) {
        final hijri = getHijriFromDate(checkDate);
        return ManaqibanInfo(
          masehiDate: checkDate,
          hijriDate: hijri,
          daysRemaining: i,
          isToday: false,
          isShifted: hijri.hDay == 12,
        );
      }
    }

    // Fallback default
    final fallbackDate = today.add(const Duration(days: 11));
    return ManaqibanInfo(
      masehiDate: fallbackDate,
      hijriDate: getHijriFromDate(fallbackDate),
      daysRemaining: 11,
      isToday: false,
    );
  }
}
