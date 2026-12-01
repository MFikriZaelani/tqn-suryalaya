import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../models/mengenal_tqn_model.dart';
import '../../services/json_service.dart';
import '../../services/font_size_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/visibilitas_panel.dart';
import '../../widgets/audio_player_widget.dart';

class MengenalTqnScreen extends StatefulWidget {
  final int initialTab;
  final String? initialTokoh;
  const MengenalTqnScreen({super.key, this.initialTab = 0, this.initialTokoh});

  @override
  State<MengenalTqnScreen> createState() => _MengenalTqnScreenState();
}

class _MengenalTqnScreenState extends State<MengenalTqnScreen>
    with TickerProviderStateMixin {
  late Future<MengenalTqnData> _dataFuture;
  late TabController _tabController;

  static const _tabs = [
    (label: 'Tentang TQN',     icon: Icons.info_outline_rounded),
    (label: 'Suryalaya',       icon: Icons.account_balance_rounded),
    (label: 'Tokoh',           icon: Icons.person_outline_rounded),
    (label: 'Wakil Talqin',    icon: Icons.people_outline_rounded),
    (label: 'Manaqib',         icon: Icons.menu_book_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _dataFuture = JsonService.loadMengenalTqn();
    _tabController = TabController(
        length: _tabs.length,
        vsync: this,
        initialIndex: widget.initialTab.clamp(0, _tabs.length - 1));
  }

  @override
  void dispose() {
    _tabController.dispose();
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
            title: 'Mengenal TQN',
            subtitle: 'Tarikat Qadiriyah Naqsyabandiyah Suryalaya',
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                tooltip: 'Visibilitas & Ukuran Huruf',
                onPressed: () => showVisibilitasPanel(
                  context,
                  showArabicSlider: false,
                  showLatinSlider: true,
                  showTranslationToggle: false,
                  translationLabel: 'Terjemahan',
                ),
              ),
            ],
          ),
          body: FutureBuilder<MengenalTqnData>(
            future: _dataFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Gagal memuat data: ${snapshot.error}',
                        style: AppStyles.body(scale: scale)),
                  ),
                );
              }
              final data = snapshot.data!;
              return Column(
                children: [
                  // ── Tab Bar ──────────────────────────────────────────
                  Container(
                    color: AppColors.primary,
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicatorColor: AppColors.gold,
                      indicatorWeight: 3,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white60,
                      labelStyle: GoogleFonts.outfit(
                          fontSize: 12 * scale, fontWeight: FontWeight.w600),
                      unselectedLabelStyle:
                          GoogleFonts.outfit(fontSize: 12 * scale),
                      tabs: _tabs
                          .map((t) => Tab(
                                child: Row(
                                  children: [
                                    Icon(t.icon, size: 14),
                                    const SizedBox(width: 5),
                                    Text(t.label),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  // ── Tab Views ─────────────────────────────────────────
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _TentangTqnTab(data: data, scale: scale),
                        _SuryalayaTab(data: data, scale: scale),
                        _TokohTab(
                          data: data,
                          scale: scale,
                          initialTokoh: widget.initialTokoh,
                        ),
                        _WakilTalqinTab(data: data, scale: scale),
                        _ManaqibTab(data: data, scale: scale),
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
}

// ═══════════════════════════════════════════════════════════════
//  TAB 1 — Tentang TQN
// ═══════════════════════════════════════════════════════════════
class _TentangTqnTab extends StatelessWidget {
  final MengenalTqnData data;
  final double scale;
  const _TentangTqnTab({required this.data, required this.scale});

  @override
  Widget build(BuildContext context) {
    final asal = data.getBagian('asal_usul_tqn');
    final sejarahTqn = data.getBagian('sejarah_tqn');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero banner
        _buildImageBanner(
          'assets/images/mengenal_tqn/suryalaya_tempo_dulu.jpg',
          'Pondok Pesantren Suryalaya',
        ),
        const SizedBox(height: 20),

        if (asal != null) ...[
          _SectionTitle(title: asal.judul, scale: scale),
          const SizedBox(height: 12),
          ...asal.paragraf.map((p) => _ParagrafWidget(paragraf: p, scale: scale)),
          const SizedBox(height: 20),
        ],

        if (sejarahTqn != null) ...[
          for (final sub in sejarahTqn.subbagian) ...[
            _SubsectionTitle(title: sub.judul, scale: scale),
            const SizedBox(height: 8),
            ...sub.paragraf.map((p) => _ParagrafWidget(paragraf: p, scale: scale)),
            const SizedBox(height: 16),
          ],
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  TAB 2 — Pesantren Suryalaya
// ═══════════════════════════════════════════════════════════════
class _SuryalayaTab extends StatelessWidget {
  final MengenalTqnData data;
  final double scale;
  const _SuryalayaTab({required this.data, required this.scale});

  @override
  Widget build(BuildContext context) {
    final sejarah = data.getBagian('sejarah_pesantren_suryalaya');
    if (sejarah == null) return const Center(child: Text('Data tidak tersedia'));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Foto carousel
        if (sejarah.gambar.isNotEmpty)
          _FotoCarousel(gambar: sejarah.gambar, scale: scale),
        const SizedBox(height: 20),
        _SectionTitle(title: sejarah.judul, scale: scale),
        const SizedBox(height: 12),
        ...sejarah.paragraf.map((p) => _ParagrafWidget(paragraf: p, scale: scale)),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  TAB 3 — Tokoh (Dipisahkan Abah Sepuh & Abah Anom)
// ═══════════════════════════════════════════════════════════════
class _TokohTab extends StatefulWidget {
  final MengenalTqnData data;
  final double scale;
  final String? initialTokoh;
  const _TokohTab({
    required this.data,
    required this.scale,
    this.initialTokoh,
  });

  @override
  State<_TokohTab> createState() => _TokohTabState();
}

class _TokohTabState extends State<_TokohTab> {
  late int _selectedTokoh; // 0: Abah Sepuh, 1: Abah Anom

  @override
  void initState() {
    super.initState();
    _selectedTokoh = widget.initialTokoh == 'abah_anom' ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final abahSepuh = widget.data.getBagian('riwayat_abah_sepuh');
    final abahAnom = widget.data.getBagian('riwayat_abah_anom');

    return Column(
      children: [
        // Segmented Switcher Abah Sepuh / Abah Anom
        Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTokoh = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _selectedTokoh == 0
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Pangersa Abah Sepuh',
                      style: GoogleFonts.outfit(
                        fontSize: 12.5 * widget.scale,
                        fontWeight: _selectedTokoh == 0
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: _selectedTokoh == 0
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTokoh = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _selectedTokoh == 1
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Pangersa Abah Anom',
                      style: GoogleFonts.outfit(
                        fontSize: 12.5 * widget.scale,
                        fontWeight: _selectedTokoh == 1
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: _selectedTokoh == 1
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Content
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_selectedTokoh == 0 && abahSepuh != null) ...[
                _TokohCard(
                  nama: 'Syaikh Abdullah Mubarok bin Nur Muhammad',
                  gelar: 'Pangersa Abah Sepuh (1836 - 1956 M)',
                  imagePath: 'assets/images/mengenal_tqn/abah_sepuh.jpg',
                  scale: widget.scale,
                ),
                const SizedBox(height: 12),
                if (abahSepuh.subjudul != null)
                  _SubsectionTitle(title: abahSepuh.subjudul!, scale: widget.scale),
                const SizedBox(height: 8),
                ...abahSepuh.paragraf
                    .map((p) => _ParagrafWidget(paragraf: p, scale: widget.scale)),
                if (abahSepuh.gambar.length > 1) ...[
                  const SizedBox(height: 16),
                  _FotoCarousel(
                      gambar: abahSepuh.gambar.skip(1).toList(),
                      scale: widget.scale),
                ],
              ] else if (_selectedTokoh == 1 && abahAnom != null) ...[
                _TokohCard(
                  nama: 'KH. Ahmad Shohibulwafa Tajul Arifin',
                  gelar: 'Pangersa Abah Anom (1915 - 2011 M)',
                  imagePath: 'assets/images/mengenal_tqn/abah_anom.jpg',
                  scale: widget.scale,
                ),
                const SizedBox(height: 12),
                if (abahAnom.subjudul != null)
                  _SubsectionTitle(title: abahAnom.subjudul!, scale: widget.scale),
                const SizedBox(height: 8),
                ...abahAnom.paragraf
                    .map((p) => _ParagrafWidget(paragraf: p, scale: widget.scale)),
                if (abahAnom.gambar.length > 1) ...[
                  const SizedBox(height: 16),
                  _FotoCarousel(
                      gambar: abahAnom.gambar.skip(1).toList(),
                      scale: widget.scale),
                ],
              ],
              const SizedBox(height: 28),
            ],
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  TAB 4 — Wakil Talqin
// ═══════════════════════════════════════════════════════════════
class _WakilTalqinTab extends StatefulWidget {
  final MengenalTqnData data;
  final double scale;
  const _WakilTalqinTab({required this.data, required this.scale});

  @override
  State<_WakilTalqinTab> createState() => _WakilTalqinTabState();
}

class _WakilTalqinTabState extends State<_WakilTalqinTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final bagian = widget.data.getBagian('wakil_talkin');
    if (bagian == null) return const Center(child: Text('Data tidak tersedia'));

    final allList = bagian.daftar;
    final filtered = _query.isEmpty
        ? allList
        : allList.where((w) =>
            w.nama.toLowerCase().contains(_query.toLowerCase()) ||
            w.alamat.toLowerCase().contains(_query.toLowerCase())).toList();

    return Column(
      children: [
        // Search bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari nama / kota…',
              hintStyle: AppStyles.bodyMuted(scale: widget.scale),
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              filled: true,
              fillColor: AppColors.primarySurface,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        // Header info
        Container(
          width: double.infinity,
          color: AppColors.goldSurface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            bagian.keterangan ?? '',
            style: AppStyles.caption(scale: widget.scale).copyWith(
              color: AppColors.goldDark,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (context, i) {
              final w = filtered[i];
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    w.no,
                    style: GoogleFonts.outfit(
                      fontSize: 12 * widget.scale,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                title: Text(
                  w.nama,
                  style: AppStyles.body(scale: widget.scale, weight: FontWeight.w600)
                      .copyWith(color: AppColors.textPrimary),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            w.alamat.replaceAll('\n', ' '),
                            style: AppStyles.caption(scale: widget.scale)
                                .copyWith(color: AppColors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (w.telp != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined,
                              size: 13, color: AppColors.textMuted),
                          const SizedBox(width: 3),
                          Text(w.telp!,
                              style: AppStyles.caption(scale: widget.scale)
                                  .copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  TAB 5 — Manaqib
// ═══════════════════════════════════════════════════════════════
class _ManaqibTab extends StatelessWidget {
  final MengenalTqnData data;
  final double scale;
  const _ManaqibTab({required this.data, required this.scale});

  @override
  Widget build(BuildContext context) {
    final manaqib = data.getBagian('manaqib');
    if (manaqib == null) return const Center(child: Text('Data tidak tersedia'));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _FotoCarousel(gambar: manaqib.gambar, scale: scale),
        const SizedBox(height: 20),
        _SectionTitle(title: manaqib.judul, scale: scale),
        const SizedBox(height: 12),
        ...manaqib.paragraf.map((p) => _ParagrafWidget(paragraf: p, scale: scale)),
        const SizedBox(height: 20),

        // Susunan Acara
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.goldSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.list_alt_rounded, color: AppColors.goldDark, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Susunan Acara Manaqib',
                    style: AppStyles.subheadline(scale: scale)
                        .copyWith(color: AppColors.goldDark),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Susunan acara dari data JSON (hardcoded karena field ada di JSON langsung):

              ..._susunanAcara().asMap().entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: AppColors.gold,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: AppStyles.body(scale: scale),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Shalawat Bani Hasyim Audio & Card
        _buildShalawatBaniHasyimCard(scale),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildShalawatBaniHasyimCard(double scale) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.goldSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppColors.goldDark,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shalawat Bani Hasyim',
                      style: GoogleFonts.outfit(
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Dibaca 3x pada akhir susunan acara Manaqib',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12 * scale,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Arabic Text
          Text(
            'اَللّٰهُــمَّ صَلِّ عَلَى النَّبِيِّ الْهَاشِمِيِّ مُحَمَّدٍوَّعَلٰى أٰلِهٖ وَسَلِّمْ تَسْلِيْمًا',
            style: GoogleFonts.amiri(
              fontSize: 22 * scale,
              fontWeight: FontWeight.bold,
              color: AppColors.textArabic,
              height: 2.0,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 10),
          // Latin
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySurface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Allāhumma shalli ‘alan-nabiyyil Hāsyimiyyi Muhammadiw wa ‘alā ālihī wa sallim taslīman.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13 * scale,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Translation
          Text(
            'Ya Allah, berikanlah rahmat dan salam kepada seorang nabi keturunan Bangsawan Hasyim, Muhammad Saw beserta keluarganya, semoga tetap selamat dan sejahtera.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13 * scale,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          // Audio Player for bani_hasyim.mp3
          const AudioPlayerWidget(
            assetPath: 'assets/data/bani_hasyim.mp3',
            title: 'Lantunan Shalawat Bani Hasyim',
            subtitle: 'Audio Manaqib Pondok Pesantren Suryalaya',
            isCard: true,
          ),
        ],
      ),
    );
  }

  List<String> _susunanAcara() => [
        'Pembukaan',
        'Pembacaan ayat suci Al-Qur\'an',
        'Pembacaan Tanbih',
        'Tawasul',
        'Pembacaan Manaqib Syaikh Abdul Qodir Jaelani',
        'Da\'wah / Tabliqul Islam oleh Mubaligh Pondok Pesantren Suryalaya',
        'Pembacaan Sholawat Bani Hasyim 3 (tiga) kali',
      ];
}

// ═══════════════════════════════════════════════════════════════
//  SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════

/// Banner gambar full-width dengan overlay dan label
Widget _buildImageBanner(String assetPath, String label) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Stack(
      children: [
        Image.asset(
          assetPath,
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 180,
            color: AppColors.primarySurface,
            child: const Center(
                child: Icon(Icons.image_not_supported_outlined,
                    color: AppColors.textMuted, size: 48)),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Text(
              label,
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final double scale;
  const _SectionTitle({required this.title, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title,
              style: AppStyles.subheadline(scale: scale)
                  .copyWith(color: AppColors.primaryDark)),
        ),
      ],
    );
  }
}

class _SubsectionTitle extends StatelessWidget {
  final String title;
  final double scale;
  const _SubsectionTitle({required this.title, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(title,
          style: AppStyles.body(scale: scale, weight: FontWeight.w600)
              .copyWith(color: AppColors.primaryDark)),
    );
  }
}

class _ParagrafWidget extends StatelessWidget {
  final TqnParagraf paragraf;
  final double scale;
  const _ParagrafWidget({required this.paragraf, required this.scale});

  @override
  Widget build(BuildContext context) {
    switch (paragraf.tipe) {
      case 'poin_list':
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (paragraf.teks?.isNotEmpty ?? false)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(paragraf.teks!,
                      style: AppStyles.body(scale: scale,
                          weight: FontWeight.w600)),
                ),
              ...paragraf.poin.map((poin) => Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Icon(Icons.circle, size: 6,
                              color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(poin, style: AppStyles.body(scale: scale))),
                      ],
                    ),
                  )),
            ],
          ),
        );

      case 'kutipan_pepatah':
      case 'kutipan_ayat':
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.goldSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border(
                left: BorderSide(color: AppColors.gold, width: 4)),
          ),
          child: Text(paragraf.teks ?? '',
              style: AppStyles.body(scale: scale,
                      weight: FontWeight.w500)
                  .copyWith(
                      color: AppColors.goldDark,
                      fontStyle: FontStyle.italic)),
        );

      case 'penutup':
        return Container(
          margin: const EdgeInsets.only(bottom: 16, top: 4),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(paragraf.teks ?? '',
              style: AppStyles.body(scale: scale,
                      weight: FontWeight.w500)
                  .copyWith(color: AppColors.primaryDark)),
        );

      default: // isi, pembuka, dll
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            paragraf.teks ?? '',
            style: AppStyles.body(scale: scale),
            textAlign: TextAlign.justify,
          ),
        );
    }
  }
}

class _FotoCarousel extends StatefulWidget {
  final List<TqnGambar> gambar;
  final double scale;
  const _FotoCarousel({required this.gambar, required this.scale});

  @override
  State<_FotoCarousel> createState() => _FotoCarouselState();
}

class _FotoCarouselState extends State<_FotoCarousel> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.gambar;
    if (photos.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _pageController,
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, i) {
                final gambar = photos[i];
                final assetPath = TqnImageMapper.resolve(gambar);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (assetPath != null)
                      Image.asset(
                        assetPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _fallbackImage(),
                      )
                    else
                      _fallbackImage(),
                    // Caption overlay
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.72)
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Text(
                          gambar.deskripsi,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11 * widget.scale,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (photos.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              photos.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentIndex == i ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: _currentIndex == i
                      ? AppColors.primary
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _fallbackImage() => Container(
        color: AppColors.primarySurface,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined,
              color: AppColors.textMuted, size: 40),
        ),
      );
}

class _TokohCard extends StatelessWidget {
  final String nama;
  final String gelar;
  final String imagePath;
  final double scale;
  const _TokohCard({
    required this.nama,
    required this.gelar,
    required this.imagePath,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              width: 80,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 80,
                height: 90,
                color: AppColors.primarySurface,
                child: const Icon(Icons.person_rounded,
                    size: 40, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    gelar,
                    style: GoogleFonts.outfit(
                      fontSize: 11 * scale,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  nama,
                  style: AppStyles.body(scale: scale, weight: FontWeight.bold)
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Guru Mursyid TQN Suryalaya',
                  style: AppStyles.caption(scale: scale)
                      .copyWith(color: AppColors.goldLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
