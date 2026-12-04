import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/format_keys.dart';
import '../../core/constants/training_data.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/position_provider.dart';
import '../../providers/training_format_provider.dart';
import '../../providers/training_level_provider.dart';
import '../../providers/training_progress_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ref.watch(trainingFormatProvider);
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final progressState = ref.watch(trainingProgressProvider);

    // Determine current day (first uncompleted day, or day 1)
    int currentDay = 1;
    for (int day = 1; day <= 30; day++) {
      final prog = progressState.daysProgress[day];
      if (prog == null || !prog.isCompleted) {
        currentDay = day;
        break;
      }
    }

    final todayModel = TrainingData.getDay(
      dayNumber: currentDay,
      format: format,
      position: position,
      level: level,
    );

    return GradientScaffold(
      nested: true,
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.gold),
            onPressed: () {
              ref.read(trainingProgressProvider.notifier).loadProgress();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Active Badges Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _BadgeChip(
                        label: format == FormatKeys.flag
                            ? l10n.formatFlagShort
                            : l10n.formatTackleShort,
                        color: format == FormatKeys.flag
                            ? AppColors.flagOrange
                            : AppColors.gold,
                        icon: format == FormatKeys.flag ? Icons.flag : Icons.shield,
                        onTap: () =>
                            context.push('/onboarding/format?from=settings'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: _BadgeChip(
                        label: l10n.positionName(position),
                        color: AppColors.gold,
                        icon: Icons.sports_football,
                        onTap: () =>
                            context.push('/onboarding/position?from=settings'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _BadgeChip(
                        label: level.toUpperCase(),
                        color: AppColors.fieldGreen,
                        icon: Icons.star,
                        onTap: () =>
                            context.push('/onboarding/level?from=settings'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Streak & Quick Stats
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.cardElevated, AppColors.cardBackground],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.goldDark, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22FFD700),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withValues(alpha: 0.15),
                      ),
                      child: const Icon(
                        Icons.local_fire_department,
                        color: AppColors.gold,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${progressState.streak} ${l10n.streakDays}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textWhite,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${progressState.completedDaysCount} / 30 ${l10n.isAr ? 'يوم مكتمل' : 'Days Completed'}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircularProgressIndicator(
                      value: progressState.completedDaysCount / 30,
                      backgroundColor: AppColors.surfaceBorder,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Today's Hero Workout Card
              Text(
                l10n.todaysPlan,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textWhite,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.surfaceBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.gold, width: 1),
                          ),
                          child: Text(
                            'DAY $currentDay',
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.timer, color: AppColors.textSecondary, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${todayModel.totalDurationMinutes} ${l10n.minutesCount}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      todayModel.localizedTitle(l10n.langCode),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textWhite,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.isAr ? 'التركيز:' : 'Focus:'} ${todayModel.localizedFocus(l10n.langCode)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.goldDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: AppColors.surfaceBorder),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '${todayModel.exercises.length} ${l10n.exercisesCount}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context.push('/training/$currentDay');
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(Icons.play_arrow, color: Colors.black),
                              label: Text(l10n.startWorkout),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.push('/library'),
                icon: const Icon(Icons.sports_football, color: AppColors.gold),
                label: Text(
                  l10n.navLibrary,
                  style: const TextStyle(color: AppColors.textWhite),
                ),
              ),
              const SizedBox(height: 24),

              // Tactical Tip Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardElevated.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: AppColors.gold, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.isAr
                            ? 'نصيحة اليوم: حافظ على انخفاض الخصر وثبات القدم الأمامية أثناء انطلاقة التسارع لتحقيق أعلى قدرة حركية.'
                            : 'Daily Tip: Keep your hips low and drive off your lead leg for maximum acceleration in 40-yard sprints.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _BadgeChip({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
