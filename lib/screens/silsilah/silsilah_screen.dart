import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../models/silsilah_model.dart';
import '../../services/json_service.dart';
import '../../services/font_size_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/visibilitas_panel.dart';

class SilsilahScreen extends StatefulWidget {
  const SilsilahScreen({super.key});

  @override
  State<SilsilahScreen> createState() => _SilsilahScreenState();
}

class _SilsilahScreenState extends State<SilsilahScreen> {
  late Future<SilsilahModel> _silsilahFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _silsilahFuture = JsonService.loadSilsilah();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontService = FontSizeService();

    return AnimatedBuilder(
      animation: fontService,
      builder: (context, _) {
        final scale = fontService.fontScale;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: IslamicAppBar(
            title: 'Silsilah Mursyid',
            subtitle: 'Thoriqot Qodiriyyah wan Naqsyabandiyyah',
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                tooltip: 'Visibilitas & Ukuran Huruf',
                onPressed: () => showVisibilitasPanel(
                  context,
                  showArabicSlider: false,
                  showLatinSlider: true,
                  showTranslationToggle: false,
                ),
              ),
            ],
          ),
          body: FutureBuilder<SilsilahModel>(
            future: _silsilahFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(
                          'Gagal memuat data silsilah',
                          style: AppStyles.headline(scale: scale),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error?.toString() ?? 'Terjadi kesalahan.',
                          textAlign: TextAlign.center,
                          style: AppStyles.bodyMuted(scale: scale),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final silsilah = snapshot.data!;
              final filteredList = silsilah.urutan.where((entry) {
                if (_searchQuery.isEmpty) return true;
                final matchNo = entry.no.toString() == _searchQuery;
                final matchLatin = entry.latin.toLowerCase().contains(_searchQuery);
                final matchArab = entry.arab.contains(_searchQuery);
                return matchNo || matchLatin || matchArab;
              }).toList();

              return Column(
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari mursyid / nomor urut (1 - ${silsilah.urutan.length})...',
                        hintStyle: AppStyles.bodyMuted(scale: scale),
                        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () => _searchController.clear(),
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.surfaceMuted.withValues(alpha: 0.5),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.6)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ),

                  // List of Mursyids
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: filteredList.length + 1, // +1 for header / footer note
                      itemBuilder: (context, index) {
                        if (index == filteredList.length) {
                          // Footer Note
                          return _buildFooterNote(silsilah, scale);
                        }

                        final item = filteredList[index];
                        final isLastRecorded = item.no >= 36;

                        return _buildSilsilahCard(item, isLastRecorded, scale);
                      },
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

  Widget _buildSilsilahCard(SilsilahEntry item, bool isLastRecorded, double scale) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isLastRecorded ? AppColors.goldSurface : AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLastRecorded ? AppColors.gold : AppColors.border,
          width: isLastRecorded ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: Number Badge & Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isLastRecorded ? AppColors.gold : AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isLastRecorded ? AppColors.gold : AppColors.primary).withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${item.no}',
                    style: TextStyle(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (isLastRecorded)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Syaikhuna Suryalaya',
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                else if (item.no == 1)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Sumber Sanad',
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Arabic Text
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isLastRecorded ? Colors.white.withValues(alpha: 0.7) : AppColors.primarySurface.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item.arab,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppStyles.arabicBody(scale: scale),
              ),
            ),
            const SizedBox(height: 10),

            // Latin Transliteration
            Text(
              item.latin,
              style: AppStyles.transliteration(scale: scale),
            ),

            if (item.keterangan != null && item.keterangan!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.keterangan!,
                style: AppStyles.bodyMuted(scale: scale),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFooterNote(SilsilahModel silsilah, double scale) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 8),
              Text(
                'Catatan Silsilah',
                style: AppStyles.subheadline(scale: scale).copyWith(color: AppColors.primaryDark),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            silsilah.keterangan,
            style: AppStyles.bodyMuted(scale: scale).copyWith(color: AppColors.primaryDark),
          ),
          if (silsilah.catatanKelanjutan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              silsilah.catatanKelanjutan,
              style: AppStyles.caption(scale: scale).copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
