import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/training_data.dart';
import '../services/local_training_progress_service.dart';
import 'training_progress_provider.dart';

export 'position_provider.dart';
export 'training_level_provider.dart';
export 'training_progress_provider.dart';

final onboardingCompleteProvider =
    StateNotifierProvider<OnboardingNotifier, bool>((ref) {
  return OnboardingNotifier();
});

class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(false) {
    _load();
  }

  OnboardingNotifier.preloaded(bool completed) : super(completed);

  static const storageKey = LocalTrainingProgressService.keyOnboarding;
  final LocalTrainingProgressService _service = LocalTrainingProgressService();

  Future<void> _load() async {
    state = await _service.isOnboardingComplete();
  }

  Future<void> complete() async {
    state = true;
    await _service.setOnboardingComplete(true);
  }

  Future<void> reset() async {
    state = false;
    await _service.setOnboardingComplete(false);
  }
}

final completedDaysProvider = Provider<List<int>>((ref) {
  final progress = ref.watch(trainingProgressProvider);
  return progress.daysProgress.entries
      .where((e) => e.value.isCompleted)
      .map((e) => e.key)
      .toList()
    ..sort();
});

final currentDayProvider = Provider<int>((ref) {
  final progress = ref.watch(trainingProgressProvider);
  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final prog = progress.daysProgress[day];
    if (prog == null || !prog.isCompleted) return day;
  }
  return TrainingData.totalDays;
});
