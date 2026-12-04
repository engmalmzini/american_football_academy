class DayProgressModel {
  final int dayNumber;
  final bool isCompleted;
  final List<String> completedExerciseIds;
  final String? completedAt;
  final int timeSpentSeconds;

  const DayProgressModel({
    required this.dayNumber,
    this.isCompleted = false,
    this.completedExerciseIds = const [],
    this.completedAt,
    this.timeSpentSeconds = 0,
  });

  factory DayProgressModel.fromJson(Map<String, dynamic> json) {
    return DayProgressModel(
      dayNumber: json['dayNumber'] as int? ?? 1,
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedExerciseIds: (json['completedExerciseIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      completedAt: json['completedAt'] as String?,
      timeSpentSeconds: json['timeSpentSeconds'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'dayNumber': dayNumber,
        'isCompleted': isCompleted,
        'completedExerciseIds': completedExerciseIds,
        'completedAt': completedAt,
        'timeSpentSeconds': timeSpentSeconds,
      };

  DayProgressModel copyWith({
    int? dayNumber,
    bool? isCompleted,
    List<String>? completedExerciseIds,
    String? completedAt,
    int? timeSpentSeconds,
  }) {
    return DayProgressModel(
      dayNumber: dayNumber ?? this.dayNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      completedExerciseIds: completedExerciseIds ?? this.completedExerciseIds,
      completedAt: completedAt ?? this.completedAt,
      timeSpentSeconds: timeSpentSeconds ?? this.timeSpentSeconds,
    );
  }
}

class TrainingProgressMap {
  final Map<int, DayProgressModel> days;

  const TrainingProgressMap({required this.days});

  static const empty = TrainingProgressMap(days: {});

  Set<String> completedIdsForDay(int dayNumber) =>
      days[dayNumber]?.completedExerciseIds.toSet() ?? {};

  Set<String> effectiveCompletedIds(
    int dayNumber,
    List<String> allExerciseIds,
  ) {
    final day = days[dayNumber];
    if (day == null) return {};
    if (day.isCompleted &&
        day.completedExerciseIds.isEmpty &&
        allExerciseIds.isNotEmpty) {
      return allExerciseIds.toSet();
    }
    return day.completedExerciseIds.toSet();
  }

  bool isDayFullyComplete(int dayNumber, int totalExercises) {
    final day = days[dayNumber];
    if (day == null) return false;
    if (day.isCompleted || day.completedAt != null) return true;
    if (totalExercises == 0) return false;
    return day.completedExerciseIds.length >= totalExercises;
  }

  DayProgressModel? day(int dayNumber) => days[dayNumber];

  List<int> fullyCompletedDayNumbers() {
    return days.values
        .where((d) => d.isCompleted || d.completedAt != null)
        .map((d) => d.dayNumber)
        .toList();
  }
}
