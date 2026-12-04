import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppDecorations {
  AppDecorations._();

  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF121826),
      AppColors.darkBackground,
      AppColors.navyDeep,
    ],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB45309),
      AppColors.goldDark,
      AppColors.gold,
    ],
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [AppColors.gold, AppColors.goldLight],
  );

  static BoxDecoration glassCard({double radius = 20}) => BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      );

  static BoxDecoration heroCard = BoxDecoration(
    gradient: heroGradient,
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: AppColors.gold.withValues(alpha: 0.28),
        blurRadius: 28,
        offset: const Offset(0, 12),
      ),
    ],
  );

  static BoxDecoration dayChip(bool isCurrent, bool isCompleted) {
    if (isCurrent) {
      return BoxDecoration(
        gradient: accentGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      );
    }
    if (isCompleted) {
      return BoxDecoration(
        color: AppColors.goldDark.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      );
    }
    return BoxDecoration(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.surfaceBorder),
    );
  }

  static BoxDecoration cardDecoration = BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.surfaceBorder, width: 1),
    boxShadow: const [
      BoxShadow(
        color: Colors.black38,
        blurRadius: 10,
        offset: Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration goldBorderCard = BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.goldDark, width: 1.5),
    boxShadow: const [
      BoxShadow(
        color: Color(0x33FFD700),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration goldGradientButton = BoxDecoration(
    gradient: const LinearGradient(
      colors: [AppColors.gold, AppColors.goldDark],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(14),
    boxShadow: const [
      BoxShadow(
        color: Color(0x44FFD700),
        blurRadius: 8,
        offset: Offset(0, 3),
      ),
    ],
  );

  static BoxDecoration fieldGreenBadge = BoxDecoration(
    color: AppColors.fieldGreenDark.withValues(alpha: 0.3),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: AppColors.fieldGreen, width: 1),
  );
}
