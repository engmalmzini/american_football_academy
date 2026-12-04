import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/training_data.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/training_format_provider.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';

class ProgramOverviewScreen extends ConsumerWidget {
  const ProgramOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ref.watch(trainingFormatProvider);
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final progressState = ref.watch(trainingProgressProvider);
    final currentDay = ref.watch(currentDayProvider);

    final days = TrainingData.allDaysForUser(
      format: format,
      position: position,
      level: level,
    );

    final completedCount = days
        .where(
          (d) => progressState.daysProgress[d.dayNumber]?.isCompleted ?? false,
        )
        .length;
    final progress =
        days.isEmpty ? 0.0 : completedCount / days.length;

    final todayModel = days.firstWhere(
      (d) => d.dayNumber == currentDay,
      orElse: () => days.first,
    );

    return GradientScaffold(
      nested: true,
      appBar: AppBar(
        title: Text(l10n.navProgram),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.isAr
                        ? 'جدول التدريب اليومي الشامل (30 يوم)'
                        : '30-Day Progressive Training Schedule',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhite,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppColors.cardElevated,
                            color: AppColors.gold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.isAr
                            ? '$completedCount / ${days.length}'
                            : '$completedCount / ${days.length}',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CurrentDayBanner(
                    dayNumber: currentDay,
                    title: todayModel.localizedTitle(l10n.langCode),
                    focus: todayModel.localizedFocus(l10n.langCode),
                    minutes: todayModel.totalDurationMinutes,
                    minutesLabel: l10n.minutesCount,
                    isAr: l10n.isAr,
                    onTap: () => context.push('/training/$currentDay'),
                  ),
                  const SizedBox(height: 14),
                  const _GridLegend(),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.92,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final dayModel = days[index];
                  final dayNum = dayModel.dayNumber;
                  final isUnlocked = progressState.isDayUnlocked(dayNum);
                  final isCompleted =
                      progressState.daysProgress[dayNum]?.isCompleted ?? false;
                  final isCurrent = dayNum == currentDay && !isCompleted;

                  return _DayCell(
                    dayNumber: dayNum,
                    isUnlocked: isUnlocked,
                    isCompleted: isCompleted,
                    isCurrent: isCurrent,
                    onTap: isUnlocked
                        ? () {
                            HapticFeedback.lightImpact();
                            context.push('/training/$dayNum');
                          }
                        : null,
                  );
                },
                childCount: days.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentDayBanner extends StatelessWidget {
  final int dayNumber;
  final String title;
  final String focus;
  final int minutes;
  final String minutesLabel;
  final bool isAr;
  final VoidCallback onTap;

  const _CurrentDayBanner({
    required this.dayNumber,
    required this.title,
    required this.focus,
    required this.minutes,
    required this.minutesLabel,
    required this.isAr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: AppDecorations.goldBorderCard,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppDecorations.accentGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$dayNumber',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'اليوم الحالي' : 'Current day',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '$focus · $minutes $minutesLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.play_circle_fill_rounded,
                color: AppColors.gold,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridLegend extends StatelessWidget {
  const _GridLegend();

  @override
  Widget build(BuildContext context) {
    final isAr = AppLocalizations.of(context).isAr;
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        _LegendDot(
          color: AppColors.gold,
          filled: true,
          label: isAr ? 'اليوم الحالي' : 'Current',
        ),
        _LegendDot(
          color: AppColors.goldDark,
          filled: false,
          label: isAr ? 'مكتمل' : 'Done',
        ),
        _LegendDot(
          color: AppColors.textMuted,
          filled: false,
          label: isAr ? 'مقفل' : 'Locked',
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final bool filled;
  final String label;

  const _LegendDot({
    required this.color,
    required this.filled,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: filled ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: color, width: 1.4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int dayNumber;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isCurrent;
  final VoidCallback? onTap;

  const _DayCell({
    required this.dayNumber,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isCurrent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color numberColor;
    if (isCurrent) {
      numberColor = Colors.black;
    } else if (isCompleted) {
      numberColor = AppColors.gold;
    } else if (isUnlocked) {
      numberColor = AppColors.textWhite;
    } else {
      numberColor = AppColors.textMuted;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: isUnlocked || isCurrent || isCompleted
              ? AppDecorations.dayChip(isCurrent, isCompleted)
              : AppDecorations.dayChip(false, false).copyWith(
                  color: AppColors.cardBackground.withValues(alpha: 0.45),
                  border: Border.all(
                    color: AppColors.surfaceBorder.withValues(alpha: 0.35),
                  ),
                ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  '$dayNumber',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: numberColor,
                    height: 1,
                  ),
                ),
              ),
              if (isCompleted)
                const PositionedDirectional(
                  top: 5,
                  end: 5,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: AppColors.gold,
                  ),
                )
              else if (!isUnlocked)
                const PositionedDirectional(
                  top: 5,
                  end: 5,
                  child: Icon(
                    Icons.lock_rounded,
                    size: 12,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
