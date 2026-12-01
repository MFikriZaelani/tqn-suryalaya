import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ManaqibanBadge extends StatelessWidget {
  final bool compact;
  final String text;

  const ManaqibanBadge({
    super.key,
    this.compact = false,
    this.text = 'Sebelasan / Manaqiban',
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.manaqibanBadge,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          '11 H',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.manaqibanBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.manaqibanBadge.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.manaqibanBadge,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.goldDark,
            ),
          ),
        ],
      ),
    );
  }
}
