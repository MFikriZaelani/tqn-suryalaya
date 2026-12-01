import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

/// Centralized Audio Service for background/continuous playback across screens.
/// Ensures audio continues playing when navigating back or switching screens.
class AppAudioService extends ChangeNotifier {
  static final AppAudioService _instance = AppAudioService._internal();
  factory AppAudioService() => _instance;
  AppAudioService._internal() {
    _init();
  }

  final AudioPlayer _player = AudioPlayer();
  AudioPlayer get player => _player;

  String? _currentAssetPath;
  String? _currentTitle;
  String? _currentSubtitle;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _playbackRate = 1.0;
  bool _isLoading = false;

  String? get currentAssetPath => _currentAssetPath;
  String? get currentTitle => _currentTitle;
  String? get currentSubtitle => _currentSubtitle;
  PlayerState get playerState => _playerState;
  Duration get duration => _duration;
  Duration get position => _position;
  double get playbackRate => _playbackRate;
  bool get isLoading => _isLoading;
  bool get isPlaying => _playerState == PlayerState.playing;
  bool get isPaused => _playerState == PlayerState.paused;
  bool get hasActiveAudio =>
      _currentAssetPath != null &&
      (_playerState == PlayerState.playing || _playerState == PlayerState.paused);

  StreamSubscription? _stateSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _positionSub;
  StreamSubscription? _completeSub;

  void _init() {
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      _playerState = state;
      notifyListeners();
    });

    _durationSub = _player.onDurationChanged.listen((d) {
      _duration = d;
      notifyListeners();
    });

    _positionSub = _player.onPositionChanged.listen((p) {
      _position = p;
      notifyListeners();
    });

    _completeSub = _player.onPlayerComplete.listen((_) {
      _position = Duration.zero;
      _playerState = PlayerState.completed;
      notifyListeners();
    });
  }

  String _cleanAssetPath(String path) {
    if (path.startsWith('assets/')) {
      return path.substring('assets/'.length);
    }
    return path;
  }

  bool isCurrentTrack(String assetPath) {
    if (_currentAssetPath == null) return false;
    final a = _cleanAssetPath(_currentAssetPath!);
    final b = _cleanAssetPath(assetPath);
    return a == b;
  }

  Future<void> togglePlayPause({
    required String assetPath,
    required String title,
    String? subtitle,
  }) async {
    try {
      final clean = _cleanAssetPath(assetPath);
      final isSameTrack = isCurrentTrack(assetPath);

      if (isSameTrack) {
        if (_playerState == PlayerState.playing) {
          await _player.pause();
        } else {
          _isLoading = true;
          notifyListeners();
          if (_playerState == PlayerState.completed) {
            await _player.seek(Duration.zero);
          }
          await _player.play(AssetSource(clean));
          _isLoading = false;
          notifyListeners();
        }
      } else {
        // Switch to a new track
        _isLoading = true;
        _currentAssetPath = assetPath;
        _currentTitle = title;
        _currentSubtitle = subtitle;
        _position = Duration.zero;
        _duration = Duration.zero;
        notifyListeners();

        await _player.stop();
        await _player.setPlaybackRate(_playbackRate);
        await _player.play(AssetSource(clean));
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error in togglePlayPause: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('Error in pause: $e');
    }
  }

  Future<void> resume() async {
    try {
      if (_currentAssetPath != null) {
        final clean = _cleanAssetPath(_currentAssetPath!);
        await _player.play(AssetSource(clean));
      }
    } catch (e) {
      debugPrint('Error in resume: $e');
    }
  }

  Future<void> seek(Duration pos) async {
    try {
      await _player.seek(pos);
    } catch (e) {
      debugPrint('Error in seek: $e');
    }
  }

  void cyclePlaybackRate() {
    final speeds = [1.0, 1.25, 1.5, 0.75];
    final currentIndex = speeds.indexOf(_playbackRate);
    final nextSpeed = speeds[(currentIndex + 1) % speeds.length];
    _playbackRate = nextSpeed;
    _player.setPlaybackRate(nextSpeed);
    notifyListeners();
  }

  Future<void> stop() async {
    try {
      await _player.stop();
      _playerState = PlayerState.stopped;
      _position = Duration.zero;
      _currentAssetPath = null;
      _currentTitle = null;
      _currentSubtitle = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error in stop: $e');
    }
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _durationSub?.cancel();
    _positionSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}

