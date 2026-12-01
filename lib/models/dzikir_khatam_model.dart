class DzikirKhatamModel {
  final String judul;
  final String keterangan;
  final String? audio;
  final List<DzikirKhatamBagian> bagian;

  DzikirKhatamModel({
    required this.judul,
    required this.keterangan,
    this.audio,
    required this.bagian,
  });

  factory DzikirKhatamModel.fromJson(Map<String, dynamic> json) {
    return DzikirKhatamModel(
      judul: json['judul'] ?? '',
      keterangan: json['keterangan'] ?? '',
      audio: json['audio'] as String?,
      bagian: (json['bagian'] as List<dynamic>?)
              ?.map((e) => DzikirKhatamBagian.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'keterangan': keterangan,
      if (audio != null) 'audio': audio,
      'bagian': bagian.map((e) => e.toJson()).toList(),
    };
  }
}

class DzikirKhatamBagian {
  final int no;
  final String judul;
  final List<DzikirKhatamItem> item;

  DzikirKhatamBagian({
    required this.no,
    required this.judul,
    required this.item,
  });

  factory DzikirKhatamBagian.fromJson(Map<String, dynamic> json) {
    return DzikirKhatamBagian(
      no: json['no'] is int ? json['no'] : int.tryParse(json['no'].toString()) ?? 0,
      judul: json['judul'] ?? '',
      item: (json['item'] as List<dynamic>?)
              ?.map((e) => DzikirKhatamItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'judul': judul,
      'item': item.map((e) => e.toJson()).toList(),
    };
  }
}

class DzikirKhatamItem {
  final String nama;
  final String arab;
  final String latin;
  final String terjemahan;
  final String? pengulangan;
  final String? catatan;

  DzikirKhatamItem({
    required this.nama,
    required this.arab,
    required this.latin,
    required this.terjemahan,
    this.pengulangan,
    this.catatan,
  });

  factory DzikirKhatamItem.fromJson(Map<String, dynamic> json) {
    return DzikirKhatamItem(
      nama: json['nama'] ?? '',
      arab: json['arab'] ?? '',
      latin: json['latin'] ?? '',
      terjemahan: json['terjemahan'] ?? '',
      pengulangan: json['pengulangan'] as String?,
      catatan: json['catatan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'arab': arab,
      'latin': latin,
      'terjemahan': terjemahan,
      if (pengulangan != null) 'pengulangan': pengulangan,
      if (catatan != null) 'catatan': catatan,
    };
  }
}

