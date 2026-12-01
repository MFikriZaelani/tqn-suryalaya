import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/font_size_service.dart';

class FontSizeControllerBar extends StatelessWidget {
  const FontSizeControllerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final fontService = FontSizeService();

    return AnimatedBuilder(
      animation: fontService,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decrease Button (A-)
              InkWell(
                onTap: fontService.decrease,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: const Row(
                    children: [
                      Text(
                        'A',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Icon(Icons.remove, size: 14, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(width: 1, height: 16, color: AppColors.border),
              const SizedBox(width: 4),
              // Current Scale indicator / Reset
              InkWell(
                onTap: fontService.reset,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(
                    '${(fontService.fontScale * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(width: 1, height: 16, color: AppColors.border),
              const SizedBox(width: 4),
              // Increase Button (A+)
              InkWell(
                onTap: fontService.increase,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: const Row(
                    children: [
                      Text(
                        'A',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Icon(Icons.add, size: 14, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
