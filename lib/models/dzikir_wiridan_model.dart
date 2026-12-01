class DzikirWiridanModel {
  final String judul;
  final String keterangan;
  final String? audio;
  final DzikirDalil? dalilPembuka;
  final List<DzikirBagian> bagian;
  final DzikirTawajjuh? tawajjuh;

  DzikirWiridanModel({
    required this.judul,
    required this.keterangan,
    this.audio,
    this.dalilPembuka,
    required this.bagian,
    this.tawajjuh,
  });

  factory DzikirWiridanModel.fromJson(Map<String, dynamic> json) {
    return DzikirWiridanModel(
      judul: json['judul'] ?? '',
      keterangan: json['keterangan'] ?? '',
      audio: json['audio'] as String?,
      dalilPembuka: json['dalil_pembuka'] != null
          ? DzikirDalil.fromJson(json['dalil_pembuka'] as Map<String, dynamic>)
          : null,
      bagian: (json['bagian'] as List<dynamic>?)
              ?.map((e) => DzikirBagian.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      tawajjuh: json['tawajjuh'] != null
          ? DzikirTawajjuh.fromJson(json['tawajjuh'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'keterangan': keterangan,
      if (audio != null) 'audio': audio,
      if (dalilPembuka != null) 'dalil_pembuka': dalilPembuka!.toJson(),
      'bagian': bagian.map((e) => e.toJson()).toList(),
      if (tawajjuh != null) 'tawajjuh': tawajjuh!.toJson(),
    };
  }
}

class DzikirDalil {
  final String arab;
  final String latin;
  final String terjemahan;

  DzikirDalil({
    required this.arab,
    required this.latin,
    required this.terjemahan,
  });

  factory DzikirDalil.fromJson(Map<String, dynamic> json) {
    return DzikirDalil(
      arab: json['arab'] ?? '',
      latin: json['latin'] ?? '',
      terjemahan: json['terjemahan'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'arab': arab,
      'latin': latin,
      'terjemahan': terjemahan,
    };
  }
}

class DzikirBagian {
  final int no;
  final String judul;
  final List<DzikirItem> item;

  DzikirBagian({
    required this.no,
    required this.judul,
    required this.item,
  });

  factory DzikirBagian.fromJson(Map<String, dynamic> json) {
    return DzikirBagian(
      no: json['no'] is int ? json['no'] : int.tryParse(json['no'].toString()) ?? 0,
      judul: json['judul'] ?? '',
      item: (json['item'] as List<dynamic>?)
              ?.map((e) => DzikirItem.fromJson(e as Map<String, dynamic>))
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

class DzikirItem {
  final String nama;
  final String arab;
  final String latin;
  final String terjemahan;
  final String? pengulangan;
  final String? catatan;

  DzikirItem({
    required this.nama,
    required this.arab,
    required this.latin,
    required this.terjemahan,
    this.pengulangan,
    this.catatan,
  });

  factory DzikirItem.fromJson(Map<String, dynamic> json) {
    return DzikirItem(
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

class DzikirTawajjuh {
  final String judul;
  final String deskripsi;
  final String? catatan;

  DzikirTawajjuh({
    required this.judul,
    required this.deskripsi,
    this.catatan,
  });

  factory DzikirTawajjuh.fromJson(Map<String, dynamic> json) {
    return DzikirTawajjuh(
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      catatan: json['catatan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'deskripsi': deskripsi,
      if (catatan != null) 'catatan': catatan,
    };
  }
}
