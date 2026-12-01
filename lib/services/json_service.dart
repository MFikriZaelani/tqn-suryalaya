import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/tanbih_model.dart';
import '../models/silsilah_model.dart';
import '../models/mengenal_tqn_model.dart';
import '../models/dzikir_wiridan_model.dart';
import '../models/dzikir_khatam_model.dart';
import '../models/tawasul_model.dart';

class JsonService {
  static TanbihModel? _cachedTanbih;
  static SilsilahModel? _cachedSilsilah;
  static MengenalTqnData? _cachedMengenalTqn;
  static DzikirWiridanModel? _cachedDzikirWiridan;
  static DzikirKhatamModel? _cachedDzikirKhatam;
  static TawasulModel? _cachedTawasul;

  static Future<TanbihModel> loadTanbih() async {
    if (_cachedTanbih != null) return _cachedTanbih!;
    final String response = await rootBundle.loadString('assets/data/tanbih.json');
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    _cachedTanbih = TanbihModel.fromJson(data);
    return _cachedTanbih!;
  }

  static Future<SilsilahModel> loadSilsilah() async {
    if (_cachedSilsilah != null) return _cachedSilsilah!;
    final String response = await rootBundle.loadString('assets/data/silsilah.json');
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    _cachedSilsilah = SilsilahModel.fromJson(data);
    return _cachedSilsilah!;
  }

  static Future<MengenalTqnData> loadMengenalTqn() async {
    if (_cachedMengenalTqn != null) return _cachedMengenalTqn!;
    final String response = await rootBundle.loadString('assets/data/mengenal_tqn.json');
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    _cachedMengenalTqn = MengenalTqnData.fromJson(data);
    return _cachedMengenalTqn!;
  }

  static Future<DzikirWiridanModel> loadDzikirWiridan() async {
    if (_cachedDzikirWiridan != null) return _cachedDzikirWiridan!;
    final String response = await rootBundle.loadString('assets/data/dikir_wiridan.json');
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    _cachedDzikirWiridan = DzikirWiridanModel.fromJson(data);
    return _cachedDzikirWiridan!;
  }

  static Future<DzikirKhatamModel> loadDzikirKhatam() async {
    if (_cachedDzikirKhatam != null) return _cachedDzikirKhatam!;
    final String response = await rootBundle.loadString('assets/data/dikir_khatam.json');
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    _cachedDzikirKhatam = DzikirKhatamModel.fromJson(data);
    return _cachedDzikirKhatam!;
  }

  static Future<TawasulModel> loadTawasul() async {
    if (_cachedTawasul != null) return _cachedTawasul!;
    final String response = await rootBundle.loadString('assets/data/tawasul.json');
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    _cachedTawasul = TawasulModel.fromJson(data);
    return _cachedTawasul!;
  }

  /// Preload all data asynchronously (used during splash screen)
  static Future<void> preloadAll() async {
    await Future.wait([
      loadTanbih(),
      loadSilsilah(),
      loadMengenalTqn(),
      loadDzikirWiridan(),
      loadDzikirKhatam(),
      loadTawasul(),
    ]);
  }
}

