// Model untuk assets/data/mengenal_tqn.json
// Struktur JSON: { judul, bagian: [ { id, judul, paragraf, gambar, subbagian, daftar } ] }

class MengenalTqnData {
  final String judul;
  final List<TqnBagian> bagian;

  MengenalTqnData({required this.judul, required this.bagian});

  factory MengenalTqnData.fromJson(Map<String, dynamic> json) {
    return MengenalTqnData(
      judul: json['judul'] ?? '',
      bagian: (json['bagian'] as List<dynamic>? ?? [])
          .map((b) => TqnBagian.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }

  TqnBagian? getBagian(String id) {
    try {
      return bagian.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  Bagian (Chapter)
// ─────────────────────────────────────────────────────────────
class TqnBagian {
  final String id;
  final String judul;
  final String? subjudul;
  final String? keterangan;
  final String? audio;
  final String? audioJudul;
  final List<TqnParagraf> paragraf;
  final List<TqnGambar> gambar;
  // Untuk bagian "sejarah_tqn" yang punya sub-bagian
  final List<TqnSubbagian> subbagian;
  // Untuk bagian "wakil_talkin" yang punya daftar
  final List<WakilTalqin> daftar;

  TqnBagian({
    required this.id,
    required this.judul,
    this.subjudul,
    this.keterangan,
    this.audio,
    this.audioJudul,
    this.paragraf = const [],
    this.gambar = const [],
    this.subbagian = const [],
    this.daftar = const [],
  });

  factory TqnBagian.fromJson(Map<String, dynamic> json) {
    return TqnBagian(
      id: json['id'] ?? '',
      judul: json['judul'] ?? '',
      subjudul: json['subjudul'] as String?,
      keterangan: json['keterangan'] as String?,
      audio: json['audio'] as String?,
      audioJudul: json['audio_judul'] as String?,
      paragraf: (json['paragraf'] as List<dynamic>? ?? [])
          .map((p) => TqnParagraf.fromJson(p as Map<String, dynamic>))
          .toList(),
      gambar: (json['gambar'] as List<dynamic>? ?? [])
          .map((g) => TqnGambar.fromJson(g as Map<String, dynamic>))
          .toList(),
      subbagian: (json['subbagian'] as List<dynamic>? ?? [])
          .map((s) => TqnSubbagian.fromJson(s as Map<String, dynamic>))
          .toList(),
      daftar: (json['daftar'] as List<dynamic>? ?? [])
          .map((d) => WakilTalqin.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Teks ringkas pertama untuk preview kartu artikel
  String get previewTeks {
    if (paragraf.isNotEmpty) {
      final first = paragraf.firstWhere(
        (p) => p.tipe == 'isi' && (p.teks?.isNotEmpty ?? false),
        orElse: () => paragraf.first,
      );
      final raw = first.teks ?? '';
      return raw.length > 150 ? '${raw.substring(0, 150)}…' : raw;
    }
    if (subbagian.isNotEmpty && subbagian.first.paragraf.isNotEmpty) {
      final raw = subbagian.first.paragraf.first.teks ?? '';
      return raw.length > 150 ? '${raw.substring(0, 150)}…' : raw;
    }
    if (keterangan != null) return keterangan!;
    return '';
  }
}

// ─────────────────────────────────────────────────────────────
//  Paragraf
// ─────────────────────────────────────────────────────────────
class TqnParagraf {
  /// isi | poin_list | kutipan_pepatah | kutipan_ayat | penutup | pembuka
  final String tipe;
  final String? teks;
  final List<String> poin;

  TqnParagraf({required this.tipe, this.teks, this.poin = const []});

  factory TqnParagraf.fromJson(Map<String, dynamic> json) {
    return TqnParagraf(
      tipe: json['tipe'] ?? 'isi',
      teks: json['teks'] as String?,
      poin: (json['poin'] as List<dynamic>? ?? [])
          .map((p) => p.toString())
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Gambar
// ─────────────────────────────────────────────────────────────
class TqnGambar {
  final String deskripsi;
  /// Path asal (media/imageX.jpeg) — kita map ke asset lokal
  final String fileAsal;

  TqnGambar({required this.deskripsi, required this.fileAsal});

  factory TqnGambar.fromJson(Map<String, dynamic> json) {
    return TqnGambar(
      deskripsi: json['deskripsi'] ?? '',
      fileAsal: json['file_asal'] ?? '',
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Sub-bagian (hanya di sejarah_tqn)
// ─────────────────────────────────────────────────────────────
class TqnSubbagian {
  final String id;
  final String judul;
  final List<TqnParagraf> paragraf;

  TqnSubbagian({required this.id, required this.judul, this.paragraf = const []});

  factory TqnSubbagian.fromJson(Map<String, dynamic> json) {
    return TqnSubbagian(
      id: json['id'] ?? '',
      judul: json['judul'] ?? '',
      paragraf: (json['paragraf'] as List<dynamic>? ?? [])
          .map((p) => TqnParagraf.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Wakil Talqin
// ─────────────────────────────────────────────────────────────
class WakilTalqin {
  final String no;
  final String nama;
  final String alamat;
  final String? telp;
  final bool adaFoto;

  WakilTalqin({
    required this.no,
    required this.nama,
    required this.alamat,
    this.telp,
    this.adaFoto = false,
  });

  factory WakilTalqin.fromJson(Map<String, dynamic> json) {
    return WakilTalqin(
      no: json['no']?.toString() ?? '',
      nama: json['nama'] ?? '',
      alamat: json['alamat'] ?? '',
      telp: json['telp'] as String?,
      adaFoto: json['ada_foto'] as bool? ?? false,
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Mapping: file_asal (media/imageX.jpeg) → asset path lokal
// ─────────────────────────────────────────────────────────────
class TqnImageMapper {
  static const _base = 'assets/images/mengenal_tqn';

  // Map deskripsi gambar → filename asset lokal
  static const Map<String, String> _byDeskripsi = {
    'Wajah Suryalaya Tempo Doeloe. Latar belakang Masjid Nurul Asror dan Menaranya':
        '$_base/suryalaya_tempo_dulu.jpg',
    'Masjid Nurul Asror': '$_base/masjid_nurul_asror.jpg',
    '(foto Pondok Pesantren Suryalaya)': '$_base/ponpes_suryalaya.jpg',
    'Syaikh Abdullah bin Nur Muhammad (Abah Sepuh)': '$_base/abah_sepuh.jpg',
    'Gapura menuju Maqam Abah Sepuh': '$_base/gapura_maqam.jpg',
    'Senja di masjid Nurul Asror': '$_base/senja_masjid.jpg',
    'Abah Anom': '$_base/abah_anom.jpg',
    'Abah Anom & Istri (Hj. Yoyoh / Ummy)': '$_base/abah_anom_istri.jpg',
    'Suasana Manaqib di Pondok Pesantren Suryalaya Tempo Dulu':
        '$_base/manaqib_tempo_dulu.jpg',
    'Silahturahmi dengan Abah Anom': '$_base/silaturahmi_abah_anom.jpg',
    'Tampak ikhwan sedang menikmati makan malam yang disediakan oleh Pondok Pesantren Suryalaya':
        '$_base/ikhwan_makan_malam.jpg',
    'Ikhwan yg datang pada saat Manaqib, datang dari berbagai daerah di Indonesia':
        '$_base/ikhwan_manaqib.jpg',
  };

  // Map file_asal → asset (fallback berbasis indeks gambar dari JSON)
  static const Map<String, String> _byFileAsal = {
    'media/image1.jpeg': '$_base/suryalaya_tempo_dulu.jpg',
    'media/image2.jpeg': '$_base/masjid_nurul_asror.jpg',
    'media/image3.jpeg': '$_base/ponpes_suryalaya.jpg',
    'media/image4.jpeg': '$_base/abah_sepuh.jpg',
    'media/image5.jpeg': '$_base/gapura_maqam.jpg',
    'media/image6.jpeg': '$_base/senja_masjid.jpg',
    'media/image7.jpeg': '$_base/abah_anom.jpg',
    'media/image8.jpeg': '$_base/abah_anom_istri.jpg',
    'media/image9.jpeg': '$_base/abah_anom2.jpg',
    'media/image67.jpeg': '$_base/manaqib_tempo_dulu.jpg',
    'media/image68.jpeg': '$_base/silaturahmi_abah_anom.jpg',
    'media/image69.jpeg': '$_base/ikhwan_makan_malam.jpg',
    'media/image70.jpeg': '$_base/ikhwan_manaqib.jpg',
  };

  static String? resolve(TqnGambar gambar) {
    return _byDeskripsi[gambar.deskripsi] ?? _byFileAsal[gambar.fileAsal];
  }

  /// Gambar cover per bagian ID
  static String? coverForBagian(String bagianId) {
    const covers = <String, String>{
      'asal_usul_tqn': '$_base/suryalaya_tempo_dulu.jpg',
      'sejarah_pesantren_suryalaya': '$_base/ponpes_suryalaya.jpg',
      'riwayat_abah_sepuh': '$_base/abah_sepuh.jpg',
      'riwayat_abah_anom': '$_base/abah_anom.jpg',
      'sejarah_tqn': '$_base/masjid_nurul_asror.jpg',
      'wakil_talkin': '$_base/silaturahmi_abah_anom.jpg',
      'manaqib': '$_base/manaqib_tempo_dulu.jpg',
    };
    return covers[bagianId];
  }
}
