class TanbihModel {
  final String judul;
  final String sumber;
  final String tempatTanggal;
  final String penyampai;
  final List<TanbihVersi> versi;

  TanbihModel({
    required this.judul,
    required this.sumber,
    required this.tempatTanggal,
    required this.penyampai,
    required this.versi,
  });

  factory TanbihModel.fromJson(Map<String, dynamic> json) {
    return TanbihModel(
      judul: json['judul'] ?? '',
      sumber: json['sumber'] ?? '',
      tempatTanggal: json['tempat_tanggal'] ?? '',
      penyampai: json['penyampai'] ?? '',
      versi: (json['versi'] as List<dynamic>?)
              ?.map((v) => TanbihVersi.fromJson(v as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'sumber': sumber,
      'tempat_tanggal': tempatTanggal,
      'penyampai': penyampai,
      'versi': versi.map((v) => v.toJson()).toList(),
    };
  }

  TanbihVersi? getVersi(String langCode) {
    try {
      return versi.firstWhere((v) => v.bahasa == langCode);
    } catch (_) {
      return versi.isNotEmpty ? versi.first : null;
    }
  }
}

class TanbihVersi {
  final String bahasa; // 'id' | 'su'
  final String label; // 'Bahasa Indonesia' | 'Basa Sunda'
  final List<TanbihParagraf> paragraf;
  final List<String> ranggeuyanMutiara; // Optional, present in Sunda version

  TanbihVersi({
    required this.bahasa,
    required this.label,
    required this.paragraf,
    this.ranggeuyanMutiara = const [],
  });

  factory TanbihVersi.fromJson(Map<String, dynamic> json) {
    return TanbihVersi(
      bahasa: json['bahasa'] ?? '',
      label: json['label'] ?? '',
      paragraf: (json['paragraf'] as List<dynamic>?)
              ?.map((p) => TanbihParagraf.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      ranggeuyanMutiara: (json['ranggeuyan_mutiara'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bahasa': bahasa,
      'label': label,
      'paragraf': paragraf.map((p) => p.toJson()).toList(),
      if (ranggeuyanMutiara.isNotEmpty)
        'ranggeuyan_mutiara': ranggeuyanMutiara,
    };
  }
}

class TanbihParagraf {
  final String tipe; // 'pembuka' | 'isi' | 'poin_list' | 'kutipan_ayat' | 'kutipan_pepatah' | 'penutup'
  final String? teks;
  final String? rujukan;
  final List<TanbihPoin> poin;

  TanbihParagraf({
    required this.tipe,
    this.teks,
    this.rujukan,
    this.poin = const [],
  });

  factory TanbihParagraf.fromJson(Map<String, dynamic> json) {
    return TanbihParagraf(
      tipe: json['tipe'] ?? 'isi',
      teks: json['teks'] as String?,
      rujukan: json['rujukan'] as String?,
      poin: (json['poin'] as List<dynamic>?)
              ?.map((p) => TanbihPoin.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipe': tipe,
      if (teks != null) 'teks': teks,
      if (rujukan != null) 'rujukan': rujukan,
      if (poin.isNotEmpty) 'poin': poin.map((p) => p.toJson()).toList(),
    };
  }
}

class TanbihPoin {
  final int no;
  final String teks;

  TanbihPoin({
    required this.no,
    required this.teks,
  });

  factory TanbihPoin.fromJson(Map<String, dynamic> json) {
    return TanbihPoin(
      no: json['no'] is int ? json['no'] : int.tryParse(json['no'].toString()) ?? 0,
      teks: json['teks'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'teks': teks,
    };
  }
}
