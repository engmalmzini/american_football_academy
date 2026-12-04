import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/position_keys.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/position_provider.dart';
import '../../providers/training_format_provider.dart';
import '../../services/local_training_progress_service.dart';

class PositionSelectionScreen extends ConsumerWidget {
  final bool fromSettings;

  const PositionSelectionScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ref.watch(trainingFormatProvider);
    final selectedPosition = ref.watch(positionProvider);

    final availablePositions = PositionKeys.positionsForFormat(format);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectPositionTitle),
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  context.push('/position-quiz?from=${fromSettings ? 'settings' : 'onboarding'}');
                },
                icon: const Icon(Icons.psychology, color: AppColors.gold),
                label: Text(
                  l10n.takeQuiz,
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.gold, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.isAr
                    ? 'اختر مركزك الرئيسي لتخصيص الخطة التدريبية اليومية:'
                    : 'Choose your position to personalize your daily training drills:',
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: availablePositions.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final posKey = availablePositions[index];
                    final isSelected = selectedPosition == posKey;

                    return GestureDetector(
                      onTap: () {
                        ref.read(positionProvider.notifier).setPosition(posKey);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.cardElevated : AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? AppColors.gold : AppColors.surfaceBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.gold.withValues(alpha: 0.2)
                                    : AppColors.surfaceBorder,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.sports_football,
                                color: isSelected ? AppColors.gold : AppColors.textSecondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.positionName(posKey),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textWhite,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.positionDesc(posKey),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle, color: AppColors.gold, size: 24),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final service = LocalTrainingProgressService();
                  await service.setOnboardingComplete(true);

                  if (context.mounted) {
                    if (fromSettings) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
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
