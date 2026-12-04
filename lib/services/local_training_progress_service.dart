import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/format_keys.dart';
import '../core/constants/position_keys.dart';
import '../core/constants/training_levels.dart';
import '../models/day_progress_model.dart';

class LocalTrainingProgressService {
  static const String keyFormat = 'ga_selected_format';
  static const String keyPosition = 'ga_selected_position';
  static const String keyLevel = 'ga_selected_level';
  static const String keyOnboarding = 'ga_onboarding_complete';
  static const String keyLocale = 'ga_selected_locale';
  static const String keyStreak = 'ga_current_streak';
  static const String keyLastWorkoutDate = 'ga_last_workout_date';
  static const String keyTotalWorkouts = 'ga_total_workouts';
  static const String keyTotalMinutes = 'ga_total_minutes';

  static String _progressKey(String format, String position, String level, int dayNumber) {
    return 'ga_progress_${format}_${position}_${level}_day_$dayNumber';
  }

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // Preferences
  Future<String> getFormat() async {
    final prefs = await _prefs;
    return FormatKeys.normalize(prefs.getString(keyFormat));
  }

  Future<void> setFormat(String format) async {
    final prefs = await _prefs;
    await prefs.setString(keyFormat, FormatKeys.normalize(format));
  }

  Future<String> getPosition(String format) async {
    final prefs = await _prefs;
    return PositionKeys.normalize(prefs.getString(keyPosition), format: format);
  }

  Future<void> setPosition(String position) async {
    final prefs = await _prefs;
    await prefs.setString(keyPosition, position);
  }

  Future<String> getLevel() async {
    final prefs = await _prefs;
    return TrainingLevels.normalize(prefs.getString(keyLevel));
  }

  Future<void> setLevel(String level) async {
    final prefs = await _prefs;
    await prefs.setString(keyLevel, level);
  }

  Future<bool> isOnboardingComplete() async {
    final prefs = await _prefs;
    return prefs.getBool(keyOnboarding) ?? false;
  }

  Future<void> setOnboardingComplete(bool complete) async {
    final prefs = await _prefs;
    await prefs.setBool(keyOnboarding, complete);
  }

  Future<String> getLocale() async {
    final prefs = await _prefs;
    return prefs.getString(keyLocale) ?? 'ar';
  }

  Future<void> setLocale(String localeCode) async {
    final prefs = await _prefs;
    await prefs.setString(keyLocale, localeCode);
  }

  // Day Progress
  Future<DayProgressModel> getDayProgress({
    required String format,
    required String position,
    required String level,
    required int dayNumber,
  }) async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString(_progressKey(format, position, level, dayNumber));
    if (jsonStr == null || jsonStr.isEmpty) {
      return DayProgressModel(dayNumber: dayNumber);
    }
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return DayProgressModel.fromJson(map);
    } catch (_) {
      return DayProgressModel(dayNumber: dayNumber);
    }
  }

  Future<void> saveDayProgress({
    required String format,
    required String position,
    required String level,
    required DayProgressModel progress,
  }) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(progress.toJson());
    await prefs.setString(
      _progressKey(format, position, level, progress.dayNumber),
      jsonStr,
    );

    if (progress.isCompleted) {
      await _updateStreakAndStats(progress.timeSpentSeconds);
    }
  }

  Future<void> _updateStreakAndStats(int durationSeconds) async {
    final prefs = await _prefs;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final lastDateStr = prefs.getString(keyLastWorkoutDate);

    int currentStreak = prefs.getInt(keyStreak) ?? 0;
    if (lastDateStr != null && lastDateStr != todayStr) {
      final lastDate = DateTime.tryParse(lastDateStr);
      if (lastDate != null) {
        final diff = DateTime.now().difference(lastDate).inDays;
        if (diff == 1) {
          currentStreak += 1;
        } else if (diff > 1) {
          currentStreak = 1;
        }
      } else {
        currentStreak = 1;
      }
    } else if (lastDateStr == null) {
      currentStreak = 1;
    }

    await prefs.setString(keyLastWorkoutDate, todayStr);
    await prefs.setInt(keyStreak, currentStreak);

    int totalWorkouts = prefs.getInt(keyTotalWorkouts) ?? 0;
    await prefs.setInt(keyTotalWorkouts, totalWorkouts + 1);

    int totalMinutes = prefs.getInt(keyTotalMinutes) ?? 0;
    final minutesToAdd = (durationSeconds / 60).ceil();
    await prefs.setInt(keyTotalMinutes, totalMinutes + minutesToAdd);
  }

  Future<int> getStreak() async {
    final prefs = await _prefs;
    return prefs.getInt(keyStreak) ?? 0;
  }

  Future<int> getTotalWorkouts() async {
    final prefs = await _prefs;
    return prefs.getInt(keyTotalWorkouts) ?? 0;
  }

  Future<int> getTotalMinutes() async {
    final prefs = await _prefs;
    return prefs.getInt(keyTotalMinutes) ?? 0;
  }

  Future<void> resetProgress() async {
    final prefs = await _prefs;
    final keys = prefs.getKeys();
    for (final k in keys) {
      if (k.startsWith('ga_progress_') || k == keyStreak || k == keyTotalWorkouts || k == keyTotalMinutes) {
        await prefs.remove(k);
      }
    }
  }
}
