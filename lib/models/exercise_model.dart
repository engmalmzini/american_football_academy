class ExerciseModel {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final String format; // 'tackle', 'flag', or 'both'
  final String targetPosition;
  final String skillLevel; // 'beginner', 'intermediate', 'advanced', or 'all'
  final String category;
  final int sets;
  final int reps;
  final int durationSeconds;
  final int restSeconds;
  final String equipmentEn;
  final String equipmentAr;
  final List<String> instructionsEn;
  final List<String> instructionsAr;
  final List<String> commonMistakesEn;
  final List<String> commonMistakesAr;
  final String safetyNotesEn;
  final String safetyNotesAr;
  final String videoAsset;
  final String thumbnailAsset;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.format,
    required this.targetPosition,
    required this.skillLevel,
    required this.category,
    required this.sets,
    required this.reps,
    required this.durationSeconds,
    required this.restSeconds,
    required this.equipmentEn,
    required this.equipmentAr,
    required this.instructionsEn,
    required this.instructionsAr,
    required this.commonMistakesEn,
    required this.commonMistakesAr,
    required this.safetyNotesEn,
    required this.safetyNotesAr,
    this.videoAsset = '',
    this.thumbnailAsset = '',
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      description: json['description'] as String? ?? '',
      descriptionAr: json['descriptionAr'] as String? ?? '',
      format: json['format'] as String? ?? 'both',
      targetPosition: json['targetPosition'] as String? ?? 'all',
      skillLevel: json['skillLevel'] as String? ?? 'all',
      category: json['category'] as String? ?? 'general',
      sets: json['sets'] as int? ?? 1,
      reps: json['reps'] as int? ?? 10,
      durationSeconds: json['durationSeconds'] as int? ?? 60,
      restSeconds: json['restSeconds'] as int? ?? 30,
      equipmentEn: json['equipmentEn'] as String? ?? 'None',
      equipmentAr: json['equipmentAr'] as String? ?? 'بدون أدوات',
      instructionsEn: (json['instructionsEn'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      instructionsAr: (json['instructionsAr'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      commonMistakesEn: (json['commonMistakesEn'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      commonMistakesAr: (json['commonMistakesAr'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      safetyNotesEn: json['safetyNotesEn'] as String? ?? '',
      safetyNotesAr: json['safetyNotesAr'] as String? ?? '',
      videoAsset: json['videoAsset'] as String? ?? '',
      thumbnailAsset: json['thumbnailAsset'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameAr': nameAr,
        'description': description,
        'descriptionAr': descriptionAr,
        'format': format,
        'targetPosition': targetPosition,
        'skillLevel': skillLevel,
        'category': category,
        'sets': sets,
        'reps': reps,
        'durationSeconds': durationSeconds,
        'restSeconds': restSeconds,
        'equipmentEn': equipmentEn,
        'equipmentAr': equipmentAr,
        'instructionsEn': instructionsEn,
        'instructionsAr': instructionsAr,
        'commonMistakesEn': commonMistakesEn,
        'commonMistakesAr': commonMistakesAr,
        'safetyNotesEn': safetyNotesEn,
        'safetyNotesAr': safetyNotesAr,
        'videoAsset': videoAsset,
        'thumbnailAsset': thumbnailAsset,
      };

  String localizedName(String langCode) => langCode == 'ar' ? nameAr : name;
  String localizedDescription(String langCode) =>
      langCode == 'ar' ? descriptionAr : description;
  String localizedEquipment(String langCode) =>
      langCode == 'ar' ? equipmentAr : equipmentEn;
  List<String> localizedInstructions(String langCode) =>
      langCode == 'ar' ? instructionsAr : instructionsEn;
  List<String> localizedMistakes(String langCode) =>
      langCode == 'ar' ? commonMistakesAr : commonMistakesEn;
  String localizedSafety(String langCode) =>
      langCode == 'ar' ? safetyNotesAr : safetyNotesEn;
}
