import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/training_levels.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/training_level_provider.dart';

class TrainingLevelSelectionScreen extends ConsumerWidget {
  final bool fromSettings;

  const TrainingLevelSelectionScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedLevel = ref.watch(trainingLevelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectLevelTitle),
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.isAr
                    ? 'حدد مستوى خبرتك الرياضية لتعديل عدد المجموعات وشدة التمارين:'
                    : 'Choose your skill level to adjust exercise difficulty and sets:',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _LevelOptionCard(
                      title: l10n.levelBeginner,
                      description: l10n.isAr
                          ? 'مناسب للمبتدئين واللاعبين الجدد لتأصيل مهارات الحركة والأساسيات.'
                          : 'Ideal for newcomers to master fundamental mechanics and footwork.',
                      icon: Icons.star_outline,
                      isSelected: selectedLevel == TrainingLevels.beginnerKey,
                      onTap: () {
                        ref
                            .read(trainingLevelProvider.notifier)
                            .setLevel(TrainingLevels.beginnerKey);
                      },
                    ),
                    const SizedBox(height: 16),
                    _LevelOptionCard(
                      title: l10n.levelIntermediate,
                      description: l10n.isAr
                          ? 'للاعبين ذوي الخبرة المتوسطة لتطوير السرعة والقوة والدقة.'
                          : 'For active athletes seeking enhanced speed, precision, and endurance.',
                      icon: Icons.star_half,
                      isSelected: selectedLevel == TrainingLevels.intermediateKey,
                      onTap: () {
                        ref
                            .read(trainingLevelProvider.notifier)
                            .setLevel(TrainingLevels.intermediateKey);
                      },
                    ),
                    const SizedBox(height: 16),
                    _LevelOptionCard(
                      title: l10n.levelAdvanced,
                      description: l10n.isAr
                          ? 'للاعبين المحترفين والنخبة لتحقيق أقصى أداء بدني وتكتيكي.'
                          : 'For competitive players aiming for peak tactical and physical mastery.',
                      icon: Icons.star,
                      isSelected: selectedLevel == TrainingLevels.advancedKey,
                      onTap: () {
                        ref
                            .read(trainingLevelProvider.notifier)
                            .setLevel(TrainingLevels.advancedKey);
                      },
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (fromSettings) {
                    context.pop();
                  } else {
                    context.push('/onboarding/position');
                  }
                },
                child: Text(l10n.continueBtn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _LevelOptionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardElevated : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.gold : AppColors.surfaceBorder,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.gold : AppColors.textSecondary,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textWhite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.gold, size: 28),
          ],
        ),
      ),
    );
  }
}
