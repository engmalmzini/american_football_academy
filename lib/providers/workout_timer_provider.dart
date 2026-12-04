import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exercise_model.dart';

class ActiveWorkoutState {
  final List<ExerciseModel> exercises;
  final int currentExerciseIndex;
  final int currentSet;
  final int secondsRemaining;
  final bool isResting;
  final bool isPaused;
  final bool isCompleted;
  final int totalTimeSpentSeconds;

  const ActiveWorkoutState({
    required this.exercises,
    this.currentExerciseIndex = 0,
    this.currentSet = 1,
    this.secondsRemaining = 0,
    this.isResting = false,
    this.isPaused = false,
    this.isCompleted = false,
    this.totalTimeSpentSeconds = 0,
  });

  ExerciseModel? get currentExercise =>
      exercises.isNotEmpty && currentExerciseIndex < exercises.length
          ? exercises[currentExerciseIndex]
          : null;
}

final workoutTimerProvider =
    StateNotifierProvider<WorkoutTimerNotifier, ActiveWorkoutState>((ref) {
  return WorkoutTimerNotifier();
});

class WorkoutTimerNotifier extends StateNotifier<ActiveWorkoutState> {
  Timer? _timer;

  WorkoutTimerNotifier() : super(const ActiveWorkoutState(exercises: []));

  void startWorkout(List<ExerciseModel> exercises) {
    _timer?.cancel();
    if (exercises.isEmpty) return;

    final first = exercises.first;
    state = ActiveWorkoutState(
      exercises: exercises,
      currentExerciseIndex: 0,
      currentSet: 1,
      secondsRemaining: first.durationSeconds,
      isResting: false,
      isPaused: false,
      isCompleted: false,
      totalTimeSpentSeconds: 0,
    );

    _startTicker();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.isPaused || state.isCompleted) return;

      final nextTimeSpent = state.totalTimeSpentSeconds + 1;

      if (state.secondsRemaining > 1) {
        state = ActiveWorkoutState(
          exercises: state.exercises,
          currentExerciseIndex: state.currentExerciseIndex,
          currentSet: state.currentSet,
          secondsRemaining: state.secondsRemaining - 1,
          isResting: state.isResting,
          isPaused: state.isPaused,
          isCompleted: state.isCompleted,
          totalTimeSpentSeconds: nextTimeSpent,
        );
      } else {
        _handleTimerEnd(nextTimeSpent);
      }
    });
  }

  void _handleTimerEnd(int timeSpent) {
    final currentEx = state.currentExercise;
    if (currentEx == null) return;

    if (state.isResting) {
      // Rest period finished -> start next set or next exercise
      if (state.currentSet < currentEx.sets) {
        state = ActiveWorkoutState(
          exercises: state.exercises,
          currentExerciseIndex: state.currentExerciseIndex,
          currentSet: state.currentSet + 1,
          secondsRemaining: currentEx.durationSeconds,
          isResting: false,
          isPaused: false,
          isCompleted: false,
          totalTimeSpentSeconds: timeSpent,
        );
      } else {
        _moveToNextExercise(timeSpent);
      }
    } else {
      // Active exercise set finished -> go to rest or next set
      if (state.currentSet < currentEx.sets) {
        state = ActiveWorkoutState(
          exercises: state.exercises,
          currentExerciseIndex: state.currentExerciseIndex,
          currentSet: state.currentSet,
          secondsRemaining: currentEx.restSeconds,
          isResting: true,
          isPaused: false,
          isCompleted: false,
          totalTimeSpentSeconds: timeSpent,
        );
      } else {
        if (state.currentExerciseIndex < state.exercises.length - 1) {
          state = ActiveWorkoutState(
            exercises: state.exercises,
            currentExerciseIndex: state.currentExerciseIndex,
            currentSet: state.currentSet,
            secondsRemaining: currentEx.restSeconds,
            isResting: true,
            isPaused: false,
            isCompleted: false,
            totalTimeSpentSeconds: timeSpent,
          );
        } else {
          // Workout Complete!
          _timer?.cancel();
          state = ActiveWorkoutState(
            exercises: state.exercises,
            currentExerciseIndex: state.currentExerciseIndex,
            currentSet: state.currentSet,
            secondsRemaining: 0,
            isResting: false,
            isPaused: false,
            isCompleted: true,
            totalTimeSpentSeconds: timeSpent,
          );
        }
      }
    }
  }

  void _moveToNextExercise(int timeSpent) {
    if (state.currentExerciseIndex < state.exercises.length - 1) {
      final nextIdx = state.currentExerciseIndex + 1;
      final nextEx = state.exercises[nextIdx];
      state = ActiveWorkoutState(
        exercises: state.exercises,
        currentExerciseIndex: nextIdx,
        currentSet: 1,
        secondsRemaining: nextEx.durationSeconds,
        isResting: false,
        isPaused: false,
        isCompleted: false,
        totalTimeSpentSeconds: timeSpent,
      );
    } else {
      _timer?.cancel();
      state = ActiveWorkoutState(
        exercises: state.exercises,
        currentExerciseIndex: state.currentExerciseIndex,
        currentSet: state.currentSet,
        secondsRemaining: 0,
        isResting: false,
        isPaused: false,
        isCompleted: true,
        totalTimeSpentSeconds: timeSpent,
      );
    }
  }

  void togglePause() {
    state = ActiveWorkoutState(
      exercises: state.exercises,
      currentExerciseIndex: state.currentExerciseIndex,
      currentSet: state.currentSet,
      secondsRemaining: state.secondsRemaining,
      isResting: state.isResting,
      isPaused: !state.isPaused,
      isCompleted: state.isCompleted,
      totalTimeSpentSeconds: state.totalTimeSpentSeconds,
    );
  }

  void skipRest() {
    if (state.isResting) {
      _handleTimerEnd(state.totalTimeSpentSeconds);
    }
  }

  void stopWorkout() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
