import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/training_data.dart';
import '../../core/utils/ad_placement.dart';
import '../../core/utils/helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/position_provider.dart';
import '../../providers/training_format_provider.dart';
import '../../providers/training_level_provider.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/workout_timer_provider.dart';
import '../../services/admob_service.dart';
import 'widgets/looping_exercise_video.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final int dayNumber;

  const WorkoutSessionScreen({
    super.key,
    required this.dayNumber,
  });

  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  bool _completionHandled = false;
  bool _handlingAd = false;
  int _lastAdExerciseIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initWorkout());
    });
  }

  Future<void> _initWorkout() async {
    final format = ref.read(trainingFormatProvider);
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);

    final dayModel = TrainingData.getDay(
      dayNumber: widget.dayNumber,
      format: format,
      position: position,
      level: level,
    );

    ref.read(workoutTimerProvider.notifier).startWorkout(dayModel.exercises);
    await _handleAdsForExercise(0, isTransition: false);
  }

  /// سياسة AdMob: إعلان المكافأة اختياري. التمرين لا يُحجب إن رفض المستخدم.
  Future<void> _offerOptionalRewardedAd() async {
    if (!mounted) return;
    if (!AdMobService.isSupported) return;

    final l10n = context.l10n;
    final points = Helpers.pointsForRewardedAd();
    final watch = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.rewardedAdTitle),
          content: Text(l10n.rewardedAdBody(points)),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.rewardedAdSkip),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.rewardedAdWatch),
            ),
          ],
        );
      },
    );

    if (watch != true || !mounted) return;

    final earned = await AdMobService.showRewardedIfReady();
    if (!earned || !mounted) return;

    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (uid != null) {
      unawaited(
        ref.read(firestoreServiceProvider).addRankPoints(uid, points),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.rewardedAdEarned(points)),
      ),
    );
  }

  Future<void> _handleAdsForExercise(
    int exerciseIndex, {
    required bool isTransition,
  }) async {
    if (!mounted || _handlingAd || exerciseIndex == _lastAdExerciseIndex) {
      return;
    }

    _handlingAd = true;
    final notifier = ref.read(workoutTimerProvider.notifier);
    final wasPaused = ref.read(workoutTimerProvider).isPaused;
    if (!wasPaused) notifier.togglePause();

    try {
      if (AdPlacement.requiresRewardedOnExerciseEntry(
        widget.dayNumber,
        exerciseIndex,
      )) {
        await _offerOptionalRewardedAd();
      } else if (isTransition &&
          AdPlacement.shouldShowInterstitialOnExerciseTransition(
            widget.dayNumber,
            exerciseIndex,
          )) {
        await AdMobService.showInterstitialIfReady();
      }
    } finally {
      _lastAdExerciseIndex = exerciseIndex;
      _handlingAd = false;
      if (!wasPaused &&
          mounted &&
          ref.read(workoutTimerProvider).isPaused &&
          !ref.read(workoutTimerProvider).isCompleted) {
        notifier.togglePause();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeState = ref.watch(workoutTimerProvider);

    ref.listen<int>(
      workoutTimerProvider.select((s) => s.currentExerciseIndex),
      (previous, next) {
        if (previous == next) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          unawaited(_handleAdsForExercise(next, isTransition: true));
        });
      },
    );

    if (activeState.isCompleted && !_completionHandled) {
      _completionHandled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          _onWorkoutFinished(l10n, activeState.totalTimeSpentSeconds),
        );
      });
    }

    final currentEx = activeState.currentExercise;
    if (currentEx == null) {
      return Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text('${l10n.isAr ? 'التمرين' : 'Exercise'} ${activeState.currentExerciseIndex + 1} / ${activeState.exercises.length}'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(workoutTimerProvider.notifier).stopWorkout();
            context.pop();
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rest Indicator or Exercise Title
              if (activeState.isResting)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold),
                  ),
                  child: Text(
                    l10n.restTime,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                )
              else
                Text(
                  currentEx.localizedName(l10n.langCode),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textWhite,
                  ),
                ),
              const SizedBox(height: 8),

              Text(
                activeState.isResting
                    ? (l10n.isAr ? 'تجهز للمجموعة التالية' : 'Prepare for next set')
                    : '${l10n.isAr ? 'المجموعة' : 'Set'} ${activeState.currentSet} / ${currentEx.sets}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              if (!activeState.isResting && currentEx.videoAsset.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ColoredBox(
                      color: Colors.black,
                      child: LoopingExerciseVideo(
                        key: ValueKey(currentEx.videoAsset),
                        assetPath: currentEx.videoAsset,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Timer Display Circle
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: CircularProgressIndicator(
                          value: activeState.secondsRemaining /
                              (activeState.isResting ? currentEx.restSeconds : currentEx.durationSeconds),
                          strokeWidth: 12,
                          backgroundColor: AppColors.surfaceBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            activeState.isResting ? AppColors.fieldGreen : AppColors.gold,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTimer(activeState.secondsRemaining),
                            style: const TextStyle(
                              fontSize: 54,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textWhite,
                            ),
                          ),
                          Text(
                            activeState.isResting ? 'REST' : 'WORK',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: activeState.isResting ? AppColors.fieldGreen : AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Execution Instructions Preview
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.isAr ? 'تنبيه الأداء:' : 'Form Tip:',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentEx.localizedInstructions(l10n.langCode).isNotEmpty
                          ? currentEx.localizedInstructions(l10n.langCode).first
                          : currentEx.localizedDescription(l10n.langCode),
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Controls Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton.filledTonal(
                    onPressed: () {
                      ref.read(workoutTimerProvider.notifier).togglePause();
                    },
                    icon: Icon(
                      activeState.isPaused ? Icons.play_arrow : Icons.pause,
                      size: 32,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.cardElevated,
                      foregroundColor: AppColors.gold,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  if (activeState.isResting)
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(workoutTimerProvider.notifier).skipRest();
                      },
                      icon: const Icon(Icons.fast_forward, color: Colors.black),
                      label: Text(l10n.skipRest),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimer(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _onWorkoutFinished(AppLocalizations l10n, int totalSeconds) async {
    await AdMobService.showInterstitialIfReady();
    if (!mounted) return;

    // Collect exercise IDs
    final format = ref.read(trainingFormatProvider);
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);

    final dayModel = TrainingData.getDay(
      dayNumber: widget.dayNumber,
      format: format,
      position: position,
      level: level,
    );

    final exerciseIds = dayModel.exercises.map((e) => e.id).toList();

    // Save completion
    ref.read(trainingProgressProvider.notifier).markDayCompleted(
          dayNumber: widget.dayNumber,
          exerciseIds: exerciseIds,
          timeSpentSeconds: totalSeconds,
        );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.workoutCompleted,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: AppColors.gold, size: 64),
            const SizedBox(height: 12),
            Text(
              l10n.isAr
                  ? 'تهانينا! لقد أتممت تدريب اليوم ${widget.dayNumber} بنجاح وتم فتح اليوم التالي.'
                  : 'Great job! Day ${widget.dayNumber} completed and next session unlocked!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/home');
            },
            child: Text(l10n.isAr ? 'العودة للرئيسية' : 'Back to Home'),
          ),
        ],
      ),
    );
  }
}
