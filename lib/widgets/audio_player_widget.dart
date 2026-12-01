import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/audio_service.dart';
import '../services/theme_service.dart';

/// Reusable Audio Player Bar and Card for Amaliah & Manaqib audios.
/// Backed by AppAudioService so playback does not stop when clicking back or navigating away.
class AudioPlayerWidget extends StatefulWidget {
  final String assetPath;
  final String title;
  final String? subtitle;
  final bool isCard; // true: embedded card; false: floating / sticky bottom bar
  final VoidCallback? onClose;

  const AudioPlayerWidget({
    super.key,
    required this.assetPath,
    required this.title,
    this.subtitle,
    this.isCard = false,
    this.onClose,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AppAudioService _audioService = AppAudioService();
  bool _isSeeking = false;
  double _dragValue = 0.0;

  @override
  void initState() {
    super.initState();
    _audioService.addListener(_onServiceUpdate);
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _audioService.removeListener(_onServiceUpdate);
    // Crucial: DO NOT stop or dispose the audio service here!
    // Playback continues seamlessly when navigating back.
    super.dispose();
  }

  bool get _isCurrentTrack => _audioService.isCurrentTrack(widget.assetPath);
  bool get _isPlaying => _isCurrentTrack && _audioService.isPlaying;
  bool get _isLoading => _isCurrentTrack && _audioService.isLoading;
  Duration get _position =>
      _isCurrentTrack ? _audioService.position : Duration.zero;
  Duration get _duration =>
      _isCurrentTrack ? _audioService.duration : Duration.zero;
  double get _playbackRate => _audioService.playbackRate;

  Future<void> _togglePlayPause() async {
    await _audioService.togglePlayPause(
      assetPath: widget.assetPath,
      title: widget.title,
      subtitle: widget.subtitle,
    );
  }

  Future<void> _seek(Duration position) async {
    if (!_isCurrentTrack) {
      await _audioService.togglePlayPause(
        assetPath: widget.assetPath,
        title: widget.title,
        subtitle: widget.subtitle,
      );
    }
    await _audioService.seek(position);
  }

  void _cycleSpeed() {
    _audioService.cyclePlaybackRate();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService().isDarkMode(context);

    if (widget.isCard) {
      return _buildCardPlayer(isDark, _isPlaying);
    }
    return _buildBottomBarPlayer(isDark, _isPlaying);
  }

  // ─────────────────────────────────────────────────────────────
  //  CARD PLAYER (for embedded section in Manaqib or items)
  // ─────────────────────────────────────────────────────────────
  Widget _buildCardPlayer(bool isDark, bool isPlaying) {
    final maxMs = _duration.inMilliseconds.toDouble();
    final currentMs = _isSeeking
        ? _dragValue
        : _position.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.gold.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkGoldSurface
                      : AppColors.goldSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppColors.darkGold : AppColors.gold,
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.audiotrack_rounded,
                  color: isDark ? AppColors.darkGoldLight : AppColors.goldDark,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.primaryDark,
                      ),
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Play/Pause Button
              InkWell(
                onTap: _togglePlayPause,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [AppColors.darkGold, AppColors.darkGoldLight]
                          : [AppColors.primary, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? AppColors.darkGold : AppColors.primary)
                            .withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: isDark ? AppColors.darkGold : AppColors.primary,
              inactiveTrackColor:
                  isDark ? Colors.white12 : AppColors.primarySurface,
              thumbColor: isDark ? AppColors.darkGoldLight : AppColors.primary,
              overlayColor: (isDark ? AppColors.darkGold : AppColors.primary)
                  .withValues(alpha: 0.2),
            ),
            child: Slider(
              min: 0.0,
              max: maxMs > 0 ? maxMs : 1.0,
              value: currentMs,
              onChanged: maxMs > 0
                  ? (value) {
                      setState(() {
                        _isSeeking = true;
                        _dragValue = value;
                      });
                    }
                  : null,
              onChangeEnd: maxMs > 0
                  ? (value) {
                      _isSeeking = false;
                      _seek(Duration(milliseconds: value.toInt()));
                    }
                  : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(_position),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : AppColors.textMuted,
                  ),
                ),
                // Speed pill
                InkWell(
                  onTap: _cycleSpeed,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_playbackRate}x',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkGoldLight
                            : AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
                Text(
                  _formatDuration(_duration),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  BOTTOM BAR PLAYER (for Screen Bottom Dock)
  // ─────────────────────────────────────────────────────────────
  Widget _buildBottomBarPlayer(bool isDark, bool isPlaying) {
    final maxMs = _duration.inMilliseconds.toDouble();
    final currentMs = _isSeeking
        ? _dragValue
        : _position.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF16251D) : const Color(0xFF0F3E26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: AppColors.gold.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top row: Title, Speed, Close
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.music_note_rounded,
                      color: AppColors.goldLight,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.outfit(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.subtitle != null)
                          Text(
                            widget.subtitle!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: AppColors.goldLight.withValues(alpha: 0.8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  // Playback speed
                  InkWell(
                    onTap: _cycleSpeed,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${_playbackRate}x',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Play/Pause Main Button
                  InkWell(
                    onTap: _togglePlayPause,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.gold,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryDark,
                              ),
                            )
                          : Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: AppColors.primaryDark,
                              size: 24,
                            ),
                    ),
                  ),
                  if (widget.onClose != null) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white60, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Tutup Pemutar',
                      onPressed: () {
                        _audioService.stop();
                        widget.onClose!();
                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              // Slider Row
              Row(
                children: [
                  Text(
                    _formatDuration(_position),
                    style:
                        const TextStyle(fontSize: 10.5, color: Colors.white70),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 5),
                        overlayShape:
                            const RoundSliderOverlayShape(overlayRadius: 10),
                        activeTrackColor: AppColors.gold,
                        inactiveTrackColor: Colors.white24,
                        thumbColor: AppColors.goldLight,
                        overlayColor: AppColors.gold.withValues(alpha: 0.25),
                      ),
                      child: Slider(
                        min: 0.0,
                        max: maxMs > 0 ? maxMs : 1.0,
                        value: currentMs,
                        onChanged: maxMs > 0
                            ? (value) {
                                setState(() {
                                  _isSeeking = true;
                                  _dragValue = value;
                                });
                              }
                            : null,
                        onChangeEnd: maxMs > 0
                            ? (value) {
                                _isSeeking = false;
                                _seek(Duration(milliseconds: value.toInt()));
                              }
                            : null,
                      ),
                    ),
                  ),
                  Text(
                    _formatDuration(_duration),
                    style:
                        const TextStyle(fontSize: 10.5, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
