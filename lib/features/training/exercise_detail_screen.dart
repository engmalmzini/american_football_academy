import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/exercise_catalog.dart';
import '../../l10n/app_localizations.dart';
import '../shared/widgets/admob_native_ad.dart';
import 'widgets/looping_exercise_video.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;

  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    // Look up drill in catalog
    final baseId = exerciseId.split('_d').first;
    final ex = ExerciseCatalog.catalog.firstWhere(
      (e) => e.id == baseId || e.id == exerciseId,
      orElse: () => ExerciseCatalog.catalog.first,
    );

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(ex.localizedName(l10n.langCode)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ColoredBox(
                    color: Colors.black,
                    child: ex.videoAsset.isEmpty
                        ? const Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              color: AppColors.gold,
                              size: 56,
                            ),
                          )
                        : LoopingExerciseVideo(
                            key: ValueKey(ex.videoAsset),
                            assetPath: ex.videoAsset,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const AdMobNativeAd(),
              const SizedBox(height: 20),

              // Overview Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _InfoChip(label: l10n.equipmentNeeded, value: ex.localizedEquipment(l10n.langCode)),
                  _InfoChip(label: l10n.isAr ? 'المدة' : 'Duration', value: '${ex.durationSeconds}s'),
                  _InfoChip(label: l10n.isAr ? 'المجموعات' : 'Sets', value: '${ex.sets}'),
                ],
              ),
              const SizedBox(height: 24),

              // Instructions Section
              Text(
                l10n.isAr ? 'خطوات تنفيذ التمرين:' : 'Execution Steps:',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textWhite),
              ),
              const SizedBox(height: 12),
              ...ex.localizedInstructions(l10n.langCode).map(
                    (step) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.gold, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              step,
                              style: const TextStyle(color: AppColors.textWhite, fontSize: 14, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 24),

              // Common Mistakes Section
              Text(
                l10n.commonMistakes,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.gold),
              ),
              const SizedBox(height: 12),
              ...ex.localizedMistakes(l10n.langCode).map(
                    (mistake) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber, color: AppColors.errorRed, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              mistake,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 24),

              // Safety Guidance Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.goldDark),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.security, color: AppColors.gold, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          l10n.safetyGuidance,
                          style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ex.localizedSafety(l10n.langCode),
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
