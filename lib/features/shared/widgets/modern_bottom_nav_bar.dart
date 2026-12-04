import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';

class NavTabItem {
  final IconData icon;
  final String label;
  final String route;

  const NavTabItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}

class ModernBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final List<NavTabItem> tabs;
  final ValueChanged<int> onTap;

  const ModernBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
  });

  /// في RTL التبويب الأول (index 0) يظهر على اليمين — نحسب موضع المؤشر بصرياً
  int _visualSlotFromLeft(BuildContext context, int index) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    if (isRtl) return tabs.length - 1 - index;
    return index;
  }

  @override
  Widget build(BuildContext context) {
    const indicatorWidth = 36.0;
    const indicatorHeight = 3.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      child: Material(
        color: AppColors.cardBackground,
        elevation: 12,
        shadowColor: Colors.black54,
        borderRadius: BorderRadius.circular(30),
        clipBehavior: Clip.antiAlias,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.surfaceBorder.withValues(alpha: 0.5),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final count = tabs.length;
              final itemWidth = constraints.maxWidth / count;
              final visualSlot = _visualSlotFromLeft(context, currentIndex);
              final indicatorLeft =
                  visualSlot * itemWidth + (itemWidth - indicatorWidth) / 2;

              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutCubic,
                    top: 0,
                    left: indicatorLeft,
                    width: indicatorWidth,
                    height: indicatorHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    textDirection: Directionality.of(context),
                    children: List.generate(count, (index) {
                      final selected = index == currentIndex;
                      final tab = tabs[index];
                      return Expanded(
                        child: _NavBarItem(
                          icon: tab.icon,
                          label: tab.label,
                          selected: selected,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onTap(index);
                          },
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: AppColors.accent.withValues(alpha: 0.12),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.gold : AppColors.textMuted,
              size: selected ? 22 : 20,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: selected ? 10 : 9,
                height: 1.0,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? AppColors.textWhite : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
