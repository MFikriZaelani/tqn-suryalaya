class TawasulModel {
  final String judul;
  final String sumber;
  final DalilTawasul? dalilPembuka;
  final String keterangan;
  final List<TawasulItem> urutan;

  TawasulModel({
    required this.judul,
    required this.sumber,
    this.dalilPembuka,
    required this.keterangan,
    required this.urutan,
  });

  factory TawasulModel.fromJson(Map<String, dynamic> json) {
    return TawasulModel(
      judul: json['judul'] ?? '',
      sumber: json['sumber'] ?? '',
      dalilPembuka: json['dalil_pembuka'] != null
          ? DalilTawasul.fromJson(json['dalil_pembuka'] as Map<String, dynamic>)
          : null,
      keterangan: json['keterangan'] ?? '',
      urutan: (json['urutan'] as List<dynamic>?)
              ?.map((e) => TawasulItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'sumber': sumber,
      if (dalilPembuka != null) 'dalil_pembuka': dalilPembuka!.toJson(),
      'keterangan': keterangan,
      'urutan': urutan.map((e) => e.toJson()).toList(),
    };
  }
}

class DalilTawasul {
  final String rujukan;
  final String teks;

  DalilTawasul({
    required this.rujukan,
    required this.teks,
  });

  factory DalilTawasul.fromJson(Map<String, dynamic> json) {
    return DalilTawasul(
      rujukan: json['rujukan'] ?? '',
      teks: json['teks'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rujukan': rujukan,
      'teks': teks,
    };
  }
}

class TawasulItem {
  final int no;
  final String kategori;
  final String judul;
  final String arab;
  final String latin;
  final String terjemahan;
  final String? pengulangan;
  final String? catatan;

  TawasulItem({
    required this.no,
    required this.kategori,
    required this.judul,
    required this.arab,
    required this.latin,
    required this.terjemahan,
    this.pengulangan,
    this.catatan,
  });

  factory TawasulItem.fromJson(Map<String, dynamic> json) {
    return TawasulItem(
      no: json['no'] is int ? json['no'] : int.tryParse(json['no'].toString()) ?? 0,
      kategori: json['kategori'] ?? '',
      judul: json['judul'] ?? '',
      arab: json['arab'] ?? '',
      latin: json['latin'] ?? '',
      terjemahan: json['terjemahan'] ?? '',
      pengulangan: json['pengulangan'] as String?,
      catatan: json['catatan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'kategori': kategori,
      'judul': judul,
      'arab': arab,
      'latin': latin,
      'terjemahan': terjemahan,
      if (pengulangan != null) 'pengulangan': pengulangan,
      if (catatan != null) 'catatan': catatan,
    };
  }
}
