import 'exercise_model.dart';

class TrainingDayModel {
  final int dayNumber;
  final String titleEn;
  final String titleAr;
  final String focusEn;
  final String focusAr;
  final List<ExerciseModel> exercises;
  final int totalDurationMinutes;

  const TrainingDayModel({
    required this.dayNumber,
    required this.titleEn,
    required this.titleAr,
    required this.focusEn,
    required this.focusAr,
    required this.exercises,
    required this.totalDurationMinutes,
  });

  String localizedTitle(String langCode) => langCode == 'ar' ? titleAr : titleEn;
  String localizedFocus(String langCode) => langCode == 'ar' ? focusAr : focusEn;
}
