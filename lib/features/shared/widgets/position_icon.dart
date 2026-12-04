import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/position_keys.dart';

/// Visual identity per American football position.
class PositionIconStyle {
  const PositionIconStyle({
    required this.icon,
    required this.gradientColors,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final List<Color> gradientColors;
  final Color iconColor;

  static PositionIconStyle forKey(String positionKey) {
    switch (PositionKeys.normalize(positionKey)) {
      case PositionKeys.qb:
        return const PositionIconStyle(
          icon: Icons.sports_football,
          gradientColors: [Color(0xFFB45309), Color(0xFFFBBF24)],
        );
      case PositionKeys.wr:
        return const PositionIconStyle(
          icon: Icons.alt_route_rounded,
          gradientColors: [Color(0xFF0369A1), Color(0xFF38BDF8)],
        );
      case PositionKeys.rb:
        return const PositionIconStyle(
          icon: Icons.directions_run_rounded,
          gradientColors: [Color(0xFF047857), Color(0xFF34D399)],
        );
      case PositionKeys.ol:
        return const PositionIconStyle(
          icon: Icons.shield_rounded,
          gradientColors: [Color(0xFF334155), Color(0xFF94A3B8)],
        );
      case PositionKeys.te:
        return const PositionIconStyle(
          icon: Icons.handshake_rounded,
          gradientColors: [Color(0xFF6D28D9), Color(0xFFA78BFA)],
        );
      case PositionKeys.dl:
        return const PositionIconStyle(
          icon: Icons.fitness_center_rounded,
          gradientColors: [Color(0xFF9A3412), Color(0xFFF97316)],
        );
      case PositionKeys.lb:
        return const PositionIconStyle(
          icon: Icons.bolt_rounded,
          gradientColors: [Color(0xFFB91C1C), Color(0xFFF87171)],
        );
      case PositionKeys.cb:
        return const PositionIconStyle(
          icon: Icons.visibility_rounded,
          gradientColors: [Color(0xFF1D4ED8), Color(0xFF60A5FA)],
        );
      case PositionKeys.s:
        return const PositionIconStyle(
          icon: Icons.security_rounded,
          gradientColors: [Color(0xFF0F766E), Color(0xFF2DD4BF)],
        );
      case PositionKeys.k:
        return const PositionIconStyle(
          icon: Icons.sports_rounded,
          gradientColors: [Color(0xFF854D0E), Color(0xFFFACC15)],
        );
      case PositionKeys.ret:
        return const PositionIconStyle(
          icon: Icons.flash_on_rounded,
          gradientColors: [Color(0xFFC2410C), Color(0xFFFB923C)],
        );
      case PositionKeys.athletic:
      default:
        return const PositionIconStyle(
          icon: Icons.speed_rounded,
          gradientColors: [AppColors.navyDeep, AppColors.goldDark],
        );
    }
  }
}

class PositionIcon extends StatelessWidget {
  const PositionIcon({
    super.key,
    required this.positionKey,
    this.size = 48,
    this.plain = false,
  });

  final String positionKey;
  final double size;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final style = PositionIconStyle.forKey(positionKey);
    final iconSize = size * (plain ? 0.72 : 0.46);

    if (plain) {
      return Icon(style.icon, size: iconSize, color: style.gradientColors.last);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: style.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: style.gradientColors.first.withValues(alpha: 0.42),
            blurRadius: size * 0.22,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Icon(style.icon, size: iconSize, color: style.iconColor),
    );
  }
}
