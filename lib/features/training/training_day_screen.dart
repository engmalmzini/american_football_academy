import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/training_data.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/position_provider.dart';
import '../../providers/training_format_provider.dart';
import '../../providers/training_level_provider.dart';

class TrainingDayScreen extends ConsumerWidget {
  final int dayNumber;

  const TrainingDayScreen({
    super.key,
    required this.dayNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ref.watch(trainingFormatProvider);
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);

    final dayModel = TrainingData.getDay(
      dayNumber: dayNumber,
      format: format,
      position: position,
      level: level,
    );

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text('DAY $dayNumber'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Day Overview Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayModel.localizedTitle(l10n.langCode),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textWhite,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.isAr ? 'التركيز:' : 'Focus:'} ${dayModel.localizedFocus(l10n.langCode)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.timer, color: AppColors.textSecondary, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${dayModel.totalDurationMinutes} ${l10n.minutesCount}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(width: 16),
                        const Icon(Icons.fitness_center, color: AppColors.textSecondary, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${dayModel.exercises.length} ${l10n.exercisesCount}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.isAr ? 'تمارين اليوم:' : 'Daily Exercises:',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textWhite,
                ),
              ),
              const SizedBox(height: 12),

              // Exercises List
              Expanded(
                child: ListView.separated(
                  itemCount: dayModel.exercises.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final ex = dayModel.exercises[index];
                    return GestureDetector(
                      onTap: () => context.push('/exercise/${ex.id}'),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceBorder,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.localizedName(l10n.langCode),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textWhite,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${ex.sets} ${l10n.isAr ? 'مجموعات' : 'Sets'} × ${ex.durationSeconds}s',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: AppColors.gold),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Start Button
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/training/$dayNumber/workout');
                },
                icon: const Icon(Icons.play_arrow, color: Colors.black),
                label: Text(l10n.startWorkout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
