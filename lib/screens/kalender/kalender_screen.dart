import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../services/hijri_service.dart';
import '../../services/font_size_service.dart';
import '../../services/theme_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/manaqiban_badge.dart';
import '../placeholders/mengenal_tqn_screen.dart';

class KalenderScreen extends StatefulWidget {
  const KalenderScreen({super.key});

  @override
  State<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends State<KalenderScreen> {
  DateTime _currentMonth = DateTime.now();
  DateTime? _selectedDate;

  String _toArabicDigits(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((char) {
      final digit = int.tryParse(char);
      return digit != null ? arabicDigits[digit] : char;
    }).join('');
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  void _goToToday() {
    setState(() {
      _currentMonth = DateTime.now();
    });
  }

  void _showOffsetDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) {
        int tempOffset = HijriService().currentOffset;
        final activeAccount = HijriService().activeUserKey;
        final accountLabel = (activeAccount == 'guest')
            ? 'Mode Tamu'
            : activeAccount;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.tune, color: isDark ? AppColors.darkGold : AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Koreksi Tanggal Hijriah',
                    style: AppStyles.subheadline().copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.darkGold : AppColors.primary).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (isDark ? AppColors.darkGold : AppColors.primary).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.account_circle_rounded, size: 16, color: isDark ? AppColors.darkGold : AppColors.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Tersimpan untuk akun: $accountLabel',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkGold : AppColors.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Gunakan jika hisab astronomis berbeda 1 hari dengan ketetapan resmi Pondok Pesantren Suryalaya:',
                    style: AppStyles.bodyMuted(scale: 0.95).copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: () {
                          setDialogState(() {
                            tempOffset--;
                          });
                        },
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '${tempOffset > 0 ? '+' : ''}$tempOffset Hari',
                          style: AppStyles.headline(scale: 0.95).copyWith(
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () {
                          setDialogState(() {
                            tempOffset++;
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: TextStyle(
                      color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                  ),
                  onPressed: () async {
                    await HijriService().setManualOffset(tempOffset);
                    if (mounted) setState(() {});
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Koreksi tanggal tersimpan untuk $accountLabel (${tempOffset > 0 ? "+$tempOffset" : "$tempOffset"} hari).'),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showNotificationModal(BuildContext context, bool isDark) {
    final hijriService = HijriService();
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkDivider : AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: isDark ? AppColors.darkGold : AppColors.goldDark,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengingat Sebelasan (11 Hijriah)',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Otomatis aktif setiap tanggal 11 Hijriah',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: isDark ? AppColors.darkGold : AppColors.primary,
                    title: Text(
                      'Notifikasi Hari H (Tanggal 11 Hijriah)',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Mengingatkan pelaksanaan Manaqiban Syaikh Abdul Qodir Al-Jailani ra.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                    ),
                    value: hijriService.notifikasiSebelasan,
                    onChanged: (val) {
                      setModalState(() {
                        hijriService.setNotifikasiSebelasan(val);
                      });
                    },
                  ),
                  const Divider(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: isDark ? AppColors.darkGold : AppColors.primary,
                    title: Text(
                      'Pengingat H-1 (Tanggal 10 Hijriah)',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Pengingat persiapan khidmah amaliah Manaqiban esok hari.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                    ),
                    value: hijriService.notifikasiHMin1,
                    onChanged: (val) {
                      setModalState(() {
                        hijriService.setNotifikasiHMin1(val);
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _showSimulatedNotification(context, isDark);
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text(
                        'Simulasikan / Tes Notifikasi Sekarang',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSimulatedNotification(BuildContext context, bool isDark) {
    final nextM = HijriService.getNextManaqibanInfo();
    final hijriStr = HijriService.formatHijriFull(nextM.hijriDate);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkCardBg : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_active_rounded,
                  color: isDark ? AppColors.darkGold : AppColors.goldDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '🔔 Pengingat Sebelasan',
                  style: GoogleFonts.outfit(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkPrimarySurface : AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.darkPrimary : AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pondok Pesantren Suryalaya',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkGold : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hari Ini Tanggal 11 Hijriah ($hijriStr)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Waktunya pelaksanaan Amaliah Manaqiban Syaikh Abdul Qodir Al-Jailani Qs. Mari perbanyak dzikir, khotaman, dan tanbih.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                foregroundColor: isDark ? Colors.black : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup & Paham'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontService = FontSizeService();
    final hijriService = HijriService();
    final themeService = ThemeService();

    return AnimatedBuilder(
      animation: Listenable.merge([fontService, hijriService, themeService]),
      builder: (context, _) {
        final scale = fontService.fontScale;
        final isDark = themeService.isDarkMode(context);
        final nextManaqiban = HijriService.getNextManaqibanInfo();

        final masehiFormatter = DateFormat('MMMM yyyy', 'id_ID');
        String masehiTitle;
        try {
          masehiTitle = masehiFormatter.format(_currentMonth);
        } catch (_) {
          masehiTitle = '${_currentMonth.month}/${_currentMonth.year}';
        }

        // Get Hijri representation for current month
        final midMonthDate = DateTime(_currentMonth.year, _currentMonth.month, 15);
        final midMonthHijri = HijriService.getHijriFromDate(midMonthDate);
        final hijriTitle = '${HijriService.getMonthName(midMonthHijri.hMonth)} ${midMonthHijri.hYear} H';

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
          appBar: IslamicAppBar(
            title: 'Kalender Sebelasan',
            subtitle: 'Jadwal Manaqiban TQN Suryalaya',
            actions: [
              IconButton(
                icon: const Icon(Icons.tune, color: AppColors.goldLight),
                tooltip: 'Koreksi Hari Hijriah',
                onPressed: () => _showOffsetDialog(isDark),
              ),
              IconButton(
                icon: const Icon(Icons.today, color: AppColors.goldLight),
                tooltip: 'Hari Ini',
                onPressed: _goToToday,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            children: [
              // Next Manaqiban Countdown Card
              _buildUpcomingManaqibanCard(scale, nextManaqiban, isDark),
              const SizedBox(height: 14),

              // Notifikasi Sebelasan Banner Action Card
              _buildNotificationBanner(scale, isDark),
              const SizedBox(height: 16),

              // Calendar Card Container
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBg : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? const Color(0x20000000) : Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Month Navigation Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.chevron_left,
                              color: isDark ? AppColors.darkGold : AppColors.primary,
                            ),
                            onPressed: _prevMonth,
                          ),
                          Column(
                            children: [
                              Text(
                                masehiTitle,
                                style: AppStyles.headline(scale: scale * 0.85).copyWith(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hijriTitle,
                                style: AppStyles.caption(scale: scale).copyWith(
                                  color: isDark ? AppColors.darkGold : AppColors.goldDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.chevron_right,
                              color: isDark ? AppColors.darkGold : AppColors.primary,
                            ),
                            onPressed: _nextMonth,
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: isDark ? AppColors.darkDivider : AppColors.divider,
                    ),

                    // Day of week headers (Ahad - Sabtu)
                    _buildDayOfWeekHeader(scale, isDark),
                    Divider(
                      height: 1,
                      color: isDark ? AppColors.darkDivider : AppColors.divider,
                    ),

                    // Calendar Grid Cells
                    _buildCalendarGrid(scale, isDark),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Legend / Explanation Card
              _buildLegendCard(scale, isDark),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpcomingManaqibanCard(double scale, ManaqibanInfo nextM, bool isDark) {
    final hijriStr = HijriService.formatHijriFull(nextM.hijriDate);
    String masehiStr;
    try {
      masehiStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(nextM.masehiDate);
    } catch (_) {
      masehiStr = '${nextM.masehiDate.day}/${nextM.masehiDate.month}/${nextM.masehiDate.year}';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.darkPrimaryDark, AppColors.darkPrimary]
              : [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x30000000) : AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.event_available, color: AppColors.goldLight, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Manaqiban Terdekat',
                    style: AppStyles.subheadline(scale: scale * 0.9).copyWith(
                      color: AppColors.goldLight,
                    ),
                  ),
                ],
              ),
              if (nextM.isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'HARI INI',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${nextM.daysRemaining} hari lagi',
                    style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            hijriStr,
            style: AppStyles.headline(scale: scale).copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            masehiStr,
            style: AppStyles.body(scale: scale).copyWith(color: AppColors.goldLight),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationBanner(double scale, bool isDark) {
    final hijriService = HijriService();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_active_rounded,
              color: isDark ? AppColors.darkGold : AppColors.goldDark,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifikasi Sebelasan (11 Hijriah)',
                  style: GoogleFonts.outfit(
                    fontSize: 13.5 * scale,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                Text(
                  hijriService.notifikasiSebelasan ? 'Pengingat Sebelasan Aktif' : 'Notifikasi Dinonaktifkan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5 * scale,
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: isDark ? AppColors.darkGold : AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            onPressed: () => _showNotificationModal(context, isDark),
            child: Text(
              'Atur',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.5 * scale,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayOfWeekHeader(double scale, bool isDark) {
    const days = ['Ahad', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: days.map((day) {
          final isFriday = day == 'Jum';
          return Expanded(
            child: Center(
              child: Text(
                day,
                style: TextStyle(
                  fontSize: 12 * scale,
                  fontWeight: FontWeight.bold,
                  color: isFriday
                      ? (isDark ? AppColors.darkGold : AppColors.primary)
                      : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarGrid(double scale, bool isDark) {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final startWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0

    final totalCells = ((startWeekday + daysInMonth) / 7).ceil() * 7;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.85,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        final dayNumber = index - startWeekday + 1;

        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox.shrink();
        }

        final cellDate = DateTime(_currentMonth.year, _currentMonth.month, dayNumber);
        final hijri = HijriService.getHijriFromDate(cellDate);
        final isManaqiban = HijriService.isManaqibanDate(cellDate);
        final isToday = cellDate.isAtSameMomentAs(today);

        final isSelected = _selectedDate != null &&
            _selectedDate!.year == cellDate.year &&
            _selectedDate!.month == cellDate.month &&
            _selectedDate!.day == cellDate.day;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              setState(() => _selectedDate = cellDate);
              _showDateDetailModal(context, cellDate, scale, isDark);
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? AppColors.darkGold.withValues(alpha: 0.28)
                        : AppColors.gold.withValues(alpha: 0.22))
                    : isManaqiban
                        ? (isDark ? AppColors.darkGoldSurface : AppColors.goldSurface)
                        : isToday
                            ? (isDark ? AppColors.darkPrimarySurface : AppColors.primarySurface)
                            : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? (isDark ? AppColors.darkGoldLight : AppColors.goldDark)
                      : isManaqiban
                          ? (isDark ? AppColors.darkGold : AppColors.gold)
                          : isToday
                              ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                              : (isDark
                                  ? AppColors.darkBorder.withValues(alpha: 0.3)
                                  : AppColors.border.withValues(alpha: 0.3)),
                  width: isSelected ? 2.0 : (isManaqiban || isToday ? 1.5 : 0.5),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Masehi Day
                  Text(
                    '$dayNumber',
                    style: TextStyle(
                      fontSize: 15 * scale,
                      fontWeight:
                          isSelected || isManaqiban || isToday ? FontWeight.bold : FontWeight.w600,
                      color: isSelected
                          ? (isDark ? AppColors.darkGoldLight : AppColors.goldDark)
                          : isManaqiban
                              ? (isDark ? AppColors.darkGoldLight : AppColors.goldDark)
                              : isToday
                                  ? (isDark ? AppColors.darkTextArabic : AppColors.primaryDark)
                                  : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 2),

                  // Hijri Day Number (Angka Arab)
                  Text(
                    _toArabicDigits(hijri.hDay),
                    style: GoogleFonts.amiri(
                      fontSize: 12.5 * scale,
                      fontWeight:
                          isSelected || isManaqiban ? FontWeight.bold : FontWeight.w600,
                      height: 1.1,
                      color: isSelected || isManaqiban
                          ? (isDark ? AppColors.darkGoldLight : AppColors.goldDark)
                          : (isDark ? AppColors.darkTextMuted : AppColors.textMuted),
                    ),
                  ),

                  if (isManaqiban) ...[
                    const SizedBox(height: 2),
                    const ManaqibanBadge(compact: true),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendCard(double scale, bool isDark) {
    // Cari semua tanggal Manaqiban (hijri 11) di bulan yang sedang ditampilkan
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final List<DateTime> manaqibanDates = [];
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, d);
      if (HijriService.isManaqibanDate(date)) manaqibanDates.add(date);
    }

    String formatMonthAbbr(DateTime dt) {
      try {
        return DateFormat('MMM', 'id_ID').format(dt);
      } catch (_) {
        const months = [
          'Jan','Feb','Mar','Apr','Mei','Jun',
          'Jul','Agu','Sep','Okt','Nov','Des'
        ];
        return months[dt.month - 1];
      }
    }

    String formatFullDate(DateTime dt) {
      try {
        return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dt);
      } catch (_) {
        return '${dt.day}/${dt.month}/${dt.year}';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header dengan aksen kiri
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkGold : AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Jadwal Manaqiban Bulan Ini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkDivider : AppColors.divider,
          ),

          // Daftar event Manaqiban
          if (manaqibanDates.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Tidak ada jadwal Manaqiban bulan ini',
                  style: AppStyles.caption(scale: scale).copyWith(
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
              ),
            )
          else
            ...manaqibanDates.asMap().entries.map((entry) {
              final i = entry.key;
              final dt = entry.value;
              final hijri = HijriService.getHijriFromDate(dt);
              final hijriStr = '${hijri.hDay} ${HijriService.getMonthName(hijri.hMonth)} ${hijri.hYear} H';
              final monthAbbr = formatMonthAbbr(dt).toUpperCase();
              final fullDate = formatFullDate(dt);
              final isLast = i == manaqibanDates.length - 1;

              return Column(
                children: [
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MengenalTqnScreen(initialTab: 4),
                      ),
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: isLast ? const Radius.circular(16) : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Date box kiri
                          Container(
                            width: 52,
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 6),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkGoldSurface
                                  : AppColors.goldSurface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkGold.withValues(alpha: 0.5)
                                    : AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  monthAbbr,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11 * scale,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${dt.day}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 22 * scale,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                    color: isDark
                                        ? AppColors.darkGoldLight
                                        : AppColors.goldDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Info tengah
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Manaqiban',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14 * scale,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '$fullDate / $hijriStr',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11 * scale,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),
                          // Ikon info / navigasi
                          Icon(
                            Icons.chevron_right_rounded,
                            color: isDark
                                ? AppColors.darkGold.withValues(alpha: 0.7)
                                : AppColors.primary.withValues(alpha: 0.5),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: 82,
                      color: isDark ? AppColors.darkDivider : AppColors.divider,
                    ),
                ],
              );
            }),

          // Footer keterangan warna
          Divider(
            height: 1,
            color: isDark ? AppColors.darkDivider : AppColors.divider,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                        color: isDark ? AppColors.darkGold : AppColors.gold),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '= 11 Hijriah (Sebelasan)',
                  style: AppStyles.caption(scale: scale * 0.9).copyWith(
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkPrimarySurface
                        : AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                        color: isDark ? AppColors.darkPrimary : AppColors.primary),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '= Hari ini',
                  style: AppStyles.caption(scale: scale * 0.9).copyWith(
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDateDetailModal(
    BuildContext context,
    DateTime date,
    double scale,
    bool isDark,
  ) {
    final hijri = HijriService.getHijriFromDate(date);
    final isManaqiban = HijriService.isManaqibanDate(date);
    final isShiftedManaqiban = HijriService.isShiftedManaqiban(date);
    final isShiftedFriday = HijriService.isShiftedFromFriday(date);
    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    final isSeninKamis = date.weekday == DateTime.monday || date.weekday == DateTime.thursday;
    final isAyyamulBidh = hijri.hDay == 13 || hijri.hDay == 14 || hijri.hDay == 15;

    String masehiStr;
    try {
      masehiStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      masehiStr = '${date.day}/${date.month}/${date.year}';
    }

    final hijriStr = '${hijri.hDay} ${HijriService.getMonthName(hijri.hMonth)} ${hijri.hYear} H';
    final hijriArabStr = '${_toArabicDigits(hijri.hDay)} ${HijriService.getMonthName(hijri.hMonth)} ${_toArabicDigits(hijri.hYear)} هـ';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.border,
                width: 1,
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isManaqiban
                          ? (isDark ? AppColors.darkGoldSurface : AppColors.goldSurface)
                          : (isDark ? AppColors.darkPrimarySurface : AppColors.primarySurface),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isManaqiban ? Icons.event_available : Icons.calendar_today_rounded,
                      color: isManaqiban
                          ? (isDark ? AppColors.darkGoldLight : AppColors.goldDark)
                          : (isDark ? AppColors.darkGold : AppColors.primary),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          masehiStr,
                          style: GoogleFonts.outfit(
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hijriStr,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkGoldLight : AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Hijri Arabic Display Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBg : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kalender Hijriah:',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12 * scale,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      hijriArabStr,
                      style: GoogleFonts.amiri(
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkGoldLight : AppColors.primaryDark,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Badges / Amaliah Info
              if (isManaqiban) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkGoldSurface : AppColors.goldSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppColors.darkGold : AppColors.gold,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.goldDark, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isShiftedManaqiban
                                  ? 'Peringatan Manaqiban (Sabtu, 12 Hijriah)'
                                  : 'Peringatan Manaqiban (Sebelasan)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13 * scale,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isShiftedManaqiban
                                  ? 'Amaliah Manaqib Syekh Abdul Qodir Al-Jailani r.a. (Pengalihan dari hari Jumat)'
                                  : 'Amaliah Manaqib Syekh Abdul Qodir Al-Jailani r.a.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5 * scale,
                                color: isDark ? Colors.white70 : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Info Khusus Pengalihan Jumat ke Sabtu
              if (isShiftedFriday) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF232519) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkGold.withValues(alpha: 0.6)
                          : AppColors.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.goldDark, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanggal 11 Hijriah Jatuh Pada Hari Jumat',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13 * scale,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Sesuai ketentuan Pondok Pesantren Suryalaya, apabila tanggal 11 Hijriah jatuh pada hari Jumat, maka pelaksanaan amaliah Manaqiban dipindahkan ke hari Sabtu (besok, tanggal 12 Hijriah).',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5 * scale,
                                color: isDark ? Colors.white70 : AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

              if (isToday) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkPrimarySurface : AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.today_rounded, color: AppColors.primary, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Hari Ini',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkTextArabic : AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              if (isSeninKamis) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.green.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Sunnah Puasa ${date.weekday == DateTime.monday ? "Senin" : "Kamis"}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.lightGreenAccent : Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              if (isAyyamulBidh) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.brightness_2_rounded, color: Colors.amber, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Sunnah Puasa Ayyamul Bidh (${hijri.hDay} ${HijriService.getMonthName(hijri.hMonth)})',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.amberAccent : Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              const SizedBox(height: 12),

              // Action Buttons
              if (isManaqiban) ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkGold : AppColors.primary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text(
                    'Buka Mengenal Manaqib',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MengenalTqnScreen(initialTab: 4),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],

              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
