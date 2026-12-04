import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/day_progress_model.dart';
import '../services/local_training_progress_service.dart';
import 'position_provider.dart';
import 'training_format_provider.dart';
import 'training_level_provider.dart';

class ProgressState {
  final Map<int, DayProgressModel> daysProgress;
  final int streak;
  final int totalWorkouts;
  final int totalMinutes;
  final bool isLoading;

  const ProgressState({
    required this.daysProgress,
    this.streak = 0,
    this.totalWorkouts = 0,
    this.totalMinutes = 0,
    this.isLoading = true,
  });

  bool isDayUnlocked(int dayNumber) {
    if (dayNumber == 1) return true;
    final prevDay = daysProgress[dayNumber - 1];
    return prevDay?.isCompleted ?? false;
  }

  int get completedDaysCount {
    return daysProgress.values.where((d) => d.isCompleted).length;
  }
}

final trainingProgressProvider =
    StateNotifierProvider<TrainingProgressNotifier, ProgressState>((ref) {
  final format = ref.watch(trainingFormatProvider);
  final position = ref.watch(positionProvider);
  final level = ref.watch(trainingLevelProvider);
  return TrainingProgressNotifier(format: format, position: position, level: level);
});

class TrainingProgressNotifier extends StateNotifier<ProgressState> {
  final String format;
  final String position;
  final String level;
  final LocalTrainingProgressService _service = LocalTrainingProgressService();

  TrainingProgressNotifier({
    required this.format,
    required this.position,
    required this.level,
  }) : super(const ProgressState(daysProgress: {}, isLoading: true)) {
    loadProgress();
  }

  Future<void> loadProgress() async {
    state = ProgressState(
      daysProgress: state.daysProgress,
      streak: state.streak,
      totalWorkouts: state.totalWorkouts,
      totalMinutes: state.totalMinutes,
      isLoading: true,
    );

    final map = <int, DayProgressModel>{};
    for (int day = 1; day <= 30; day++) {
      final prog = await _service.getDayProgress(
        format: format,
        position: position,
        level: level,
        dayNumber: day,
      );
      map[day] = prog;
    }

    final streak = await _service.getStreak();
    final totalWorkouts = await _service.getTotalWorkouts();
    final totalMinutes = await _service.getTotalMinutes();

    state = ProgressState(
      daysProgress: map,
      streak: streak,
      totalWorkouts: totalWorkouts,
      totalMinutes: totalMinutes,
      isLoading: false,
    );
  }

  Future<void> markDayCompleted({
    required int dayNumber,
    required List<String> exerciseIds,
    required int timeSpentSeconds,
  }) async {
    final updatedProg = DayProgressModel(
      dayNumber: dayNumber,
      isCompleted: true,
      completedExerciseIds: exerciseIds,
      completedAt: DateTime.now().toIso8601String(),
      timeSpentSeconds: timeSpentSeconds,
    );

    await _service.saveDayProgress(
      format: format,
      position: position,
      level: level,
      progress: updatedProg,
    );

    await loadProgress();
  }

  Future<void> resetCurrentPlanProgress() async {
    await _service.resetProgress();
    await loadProgress();
  }
}

final trainingProgressControllerProvider = Provider<TrainingProgressNotifier>((ref) {
  return ref.read(trainingProgressProvider.notifier);
});
