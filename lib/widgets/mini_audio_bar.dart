import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/audio_service.dart';
import '../services/theme_service.dart';
import '../screens/placeholders/dzikir_wiridan_screen.dart';
import '../screens/placeholders/khotaman_screen.dart';
import '../screens/placeholders/mengenal_tqn_screen.dart';

/// Floating Mini Audio Player Bar shown on MainScreen above the bottom nav bar.
/// Keeps playback active and accessible when navigating across screens.
class MiniAudioBar extends StatelessWidget {
  const MiniAudioBar({super.key});

  void _navigateToAudioScreen(BuildContext context, String? assetPath) {
    if (assetPath == null) return;
    if (assetPath.contains('dikir_wiridan')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DzikirWiridanScreen()),
      );
    } else if (assetPath.contains('dikir_khatam')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const KhotamanScreen()),
      );
    } else if (assetPath.contains('bani_hasyim')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const MengenalTqnScreen(initialTab: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audioService = AppAudioService();
    final themeService = ThemeService();

    return AnimatedBuilder(
      animation: Listenable.merge([audioService, themeService]),
      builder: (context, _) {
        if (!audioService.hasActiveAudio) {
          return const SizedBox.shrink();
        }

        final isDark = themeService.isDarkMode(context);
        final isPlaying = audioService.isPlaying;
        final currentMs = audioService.position.inMilliseconds.toDouble();
        final maxMs = audioService.duration.inMilliseconds.toDouble();
        final progress =
            (maxMs > 0) ? (currentMs / maxMs).clamp(0.0, 1.0) : 0.0;

        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
          child: Material(
            elevation: 8,
            shadowColor: Colors.black38,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () =>
                  _navigateToAudioScreen(context, audioService.currentAssetPath),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            const Color(0xFF1B2B23),
                            const Color(0xFF14201A),
                          ]
                        : [
                            AppColors.primaryDark,
                            AppColors.primary,
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkGold.withValues(alpha: 0.35)
                        : AppColors.gold.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            // Audio Icon badge
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: (isDark
                                        ? AppColors.darkGold
                                        : AppColors.gold)
                                    .withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkGold
                                      : AppColors.goldLight,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                isPlaying
                                    ? Icons.music_note_rounded
                                    : Icons.pause_rounded,
                                color: isDark
                                    ? AppColors.darkGoldLight
                                    : AppColors.goldLight,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Title & Subtitle
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    audioService.currentTitle ??
                                        'Audio Sedang Diputar',
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    audioService.currentSubtitle ??
                                        'Pondok Pesantren Suryalaya',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            // Play/Pause button
                            IconButton(
                              icon: Icon(
                                isPlaying
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_fill_rounded,
                                color: isDark
                                    ? AppColors.darkGoldLight
                                    : AppColors.goldLight,
                                size: 32,
                              ),
                              onPressed: () {
                                if (isPlaying) {
                                  audioService.pause();
                                } else {
                                  audioService.resume();
                                }
                              },
                            ),
                            // Stop/Close button
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                                size: 20,
                              ),
                              tooltip: 'Hentikan Audio',
                              onPressed: () => audioService.stop(),
                            ),
                          ],
                        ),
                      ),
                      // Progress bar line at the bottom
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 2.5,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? AppColors.darkGold : AppColors.goldLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

