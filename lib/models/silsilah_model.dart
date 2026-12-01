class SilsilahModel {
  final String judul;
  final String keterangan;
  final String catatanKelanjutan;
  final List<SilsilahEntry> urutan;

  SilsilahModel({
    required this.judul,
    required this.keterangan,
    required this.catatanKelanjutan,
    required this.urutan,
  });

  factory SilsilahModel.fromJson(Map<String, dynamic> json) {
    return SilsilahModel(
      judul: json['judul'] ?? '',
      keterangan: json['keterangan'] ?? '',
      catatanKelanjutan: json['catatan_kelanjutan'] ?? '',
      urutan: (json['urutan'] as List<dynamic>?)
              ?.map((e) => SilsilahEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'keterangan': keterangan,
      'catatan_kelanjutan': catatanKelanjutan,
      'urutan': urutan.map((e) => e.toJson()).toList(),
    };
  }
}

class SilsilahEntry {
  final int no;
  final String arab;
  final String latin;
  final String? keterangan;

  SilsilahEntry({
    required this.no,
    required this.arab,
    required this.latin,
    this.keterangan,
  });

  factory SilsilahEntry.fromJson(Map<String, dynamic> json) {
    return SilsilahEntry(
      no: json['no'] is int ? json['no'] : int.tryParse(json['no'].toString()) ?? 0,
      arab: json['arab'] ?? '',
      latin: json['latin'] ?? '',
      keterangan: json['keterangan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'arab': arab,
      'latin': latin,
      if (keterangan != null) 'keterangan': keterangan,
    };
  }
}
