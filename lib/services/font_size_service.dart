import 'package:flutter/material.dart';

class FontSizeService extends ChangeNotifier {
  static final FontSizeService _instance = FontSizeService._internal();
  factory FontSizeService() => _instance;
  FontSizeService._internal();

  // ── Global font scale (shared across app) ───────────────────
  double _fontScale = 1.0;
  double get fontScale => _fontScale;

  void increase() {
    if (_fontScale < 1.5) {
      _fontScale += 0.1;
      notifyListeners();
    }
  }

  void decrease() {
    if (_fontScale > 0.85) {
      _fontScale -= 0.1;
      notifyListeners();
    }
  }

  void reset() {
    _fontScale = 1.0;
    notifyListeners();
  }

  void setScale(double scale) {
    _fontScale = scale.clamp(0.85, 1.5);
    notifyListeners();
  }

  // ── Per-screen: Arabic, Latin & Translation Visibility & Sizes ─────
  bool   _showArabic      = true;
  bool   _showLatin       = true;
  bool   _showTranslation = true;

  double _arabicSize      = 22.0;
  double _latinSize       = 15.0;
  double _translationSize = 14.0;

  bool   get showArabic       => _showArabic;
  bool   get showLatin        => _showLatin;
  bool   get showTranslation  => _showTranslation;

  double get arabicSize       => _arabicSize;
  double get latinSize        => _latinSize;
  double get translationSize  => _translationSize;

  void setShowArabic(bool v) {
    if (_showArabic != v) {
      _showArabic = v;
      notifyListeners();
    }
  }

  void setShowLatin(bool v) {
    if (_showLatin != v) {
      _showLatin = v;
      notifyListeners();
    }
  }

  void setShowTranslation(bool v) {
    if (_showTranslation != v) {
      _showTranslation = v;
      notifyListeners();
    }
  }

  void toggleArabic() {
    _showArabic = !_showArabic;
    notifyListeners();
  }

  void toggleLatin() {
    _showLatin = !_showLatin;
    notifyListeners();
  }

  void toggleTranslation() {
    _showTranslation = !_showTranslation;
    notifyListeners();
  }

  void setArabicSize(double v) {
    _arabicSize = v.clamp(14.0, 38.0);
    notifyListeners();
  }

  void setLatinSize(double v) {
    _latinSize = v.clamp(10.0, 28.0);
    notifyListeners();
  }

  void setTranslationSize(double v) {
    _translationSize = v.clamp(10.0, 26.0);
    notifyListeners();
  }
}

