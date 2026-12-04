import 'dart:math';
import '../../models/exercise_model.dart';
import '../../models/training_day_model.dart';
import 'exercise_catalog.dart';
import 'format_keys.dart';
import 'position_keys.dart';
import 'training_levels.dart';

class TrainingData {
  TrainingData._();

  static const int totalDays = 30;

  static List<TrainingDayModel> allDaysForUser({
    required String format,
    required String position,
    required String level,
  }) {
    return List.generate(
      totalDays,
      (index) => getDay(
        dayNumber: index + 1,
        format: format,
        position: position,
        level: level,
      ),
    );
  }

  static TrainingDayModel getDay({
    required int dayNumber,
    required String format,
    required String position,
    required String level,
  }) {
    final normFormat = FormatKeys.normalize(format);
    final normPos = PositionKeys.normalize(position, format: normFormat);
    final normLevel = TrainingLevels.normalize(level);

    final exercises = getExercisesForDay(
      dayNumber: dayNumber,
      format: normFormat,
      position: normPos,
      level: normLevel,
    );

    final totalMinutes = exercises.fold<int>(
      0,
      (sum, e) => sum + (e.durationSeconds ~/ 60) * e.sets,
    ).clamp(15, 60);

    return TrainingDayModel(
      dayNumber: dayNumber,
      titleEn: _titleEnForDay(dayNumber, normPos),
      titleAr: _titleArForDay(dayNumber, normPos),
      focusEn: _focusEnForDay(dayNumber),
      focusAr: _focusArForDay(dayNumber),
      exercises: exercises,
      totalDurationMinutes: totalMinutes,
    );
  }

  static List<ExerciseModel> getExercisesForDay({
    required int dayNumber,
    required String format,
    required String position,
    required String level,
  }) {
    final pool = ExerciseCatalog.getFiltered(
      format: format,
      position: position,
      level: level,
    );

    // Seeded random for reproducible days per format/position/level
    final seed = dayNumber * 1000 +
        format.hashCode +
        position.hashCode +
        level.hashCode;
    final rand = Random(seed);

    final result = <ExerciseModel>[];

    // 1. Warmup exercise
    final warmups = pool.where((e) => e.category == 'warmup').toList();
    if (warmups.isNotEmpty) {
      result.add(_adjustForLevel(warmups[rand.nextInt(warmups.length)], level, dayNumber));
    } else {
      final athletic = pool.where((e) => e.targetPosition == PositionKeys.athletic).toList();
      if (athletic.isNotEmpty) {
        result.add(_adjustForLevel(athletic[rand.nextInt(athletic.length)], level, dayNumber));
      }
    }

    // 2. Position specific & primary skills (2 to 3 exercises)
    final positionDrills = pool.where((e) => e.targetPosition == position || e.targetPosition == PositionKeys.athletic).toList();
    if (positionDrills.isNotEmpty) {
      final shuffled = List<ExerciseModel>.from(positionDrills)..shuffle(rand);
      final count = min(3, shuffled.length);
      for (var i = 0; i < count; i++) {
        if (!result.any((e) => e.id == shuffled[i].id)) {
          result.add(_adjustForLevel(shuffled[i], level, dayNumber));
        }
      }
    }

    // 3. Agility / Speed / Flag Pulling / Conditioning finisher
    final finishers = pool.where((e) => e.category == 'agility' || e.category == 'speed' || e.category == 'flag_pulling').toList();
    if (finishers.isNotEmpty) {
      final selected = finishers[rand.nextInt(finishers.length)];
      if (!result.any((e) => e.id == selected.id)) {
        result.add(_adjustForLevel(selected, level, dayNumber));
      }
    }

    // Fallback: If result is less than 3, grab any available exercises from pool
    if (result.length < 3) {
      for (final ex in pool) {
        if (!result.any((e) => e.id == ex.id)) {
          result.add(_adjustForLevel(ex, level, dayNumber));
          if (result.length >= 4) break;
        }
      }
    }

    return result;
  }

  static ExerciseModel _adjustForLevel(
    ExerciseModel base,
    String level,
    int dayNumber,
  ) {
    int setMultiplier = 1;
    int durationBoost = 0;

    if (level == TrainingLevels.intermediateKey) {
      setMultiplier = 1;
      durationBoost = 15;
    } else if (level == TrainingLevels.advancedKey) {
      setMultiplier = 2;
      durationBoost = 30;
    }

    final dayProgressiveSec = (dayNumber ~/ 6) * 10;

    return ExerciseModel(
      id: '${base.id}_d$dayNumber',
      name: base.name,
      nameAr: base.nameAr,
      description: base.description,
      descriptionAr: base.descriptionAr,
      format: base.format,
      targetPosition: base.targetPosition,
      skillLevel: level,
      category: base.category,
      sets: (base.sets + (setMultiplier - 1)).clamp(1, 5),
      reps: base.reps,
      durationSeconds: (base.durationSeconds + durationBoost + dayProgressiveSec).clamp(30, 300),
      restSeconds: base.restSeconds,
      equipmentEn: base.equipmentEn,
      equipmentAr: base.equipmentAr,
      instructionsEn: base.instructionsEn,
      instructionsAr: base.instructionsAr,
      commonMistakesEn: base.commonMistakesEn,
      commonMistakesAr: base.commonMistakesAr,
      safetyNotesEn: base.safetyNotesEn,
      safetyNotesAr: base.safetyNotesAr,
      videoAsset: base.videoAsset,
      thumbnailAsset: base.thumbnailAsset,
    );
  }

  static String _titleEnForDay(int day, String pos) {
    const titles = [
      'Day 1: Athletic Stance & Fundamentals',
      'Day 2: Footwork & Reaction Speed',
      'Day 3: Agility & Lateral Explosion',
      'Day 4: Position Mechanics & Precision',
      'Day 5: Speed Acceleration Drive',
      'Day 6: Conditioning & Endurance',
      'Day 7: Week 1 Mastery Review',
      'Day 8: Rapid Change of Direction',
      'Day 9: Ball Control & Target Drills',
      'Day 10: Route Precision & Breaks',
      'Day 11: Tactical Positioning',
      'Day 12: High-Point Skill & Execution',
      'Day 13: Evasion & Coverage Technique',
      'Day 14: Week 2 Performance Assessment',
      'Day 15: Explosive First-Step Power',
      'Day 16: Speed Sprint Mechanics',
      'Day 17: Read & React Reaction',
      'Day 18: Advanced Pursuit Angles',
      'Day 19: High-Intensity Intervals',
      'Day 20: Pressure Situations',
      'Day 21: Week 3 Elite Progression',
      'Day 22: Tactical Scheme Mastery',
      'Day 23: Complete Playbook Execution',
      'Day 24: Turnovers & Ball Security',
      'Day 25: Speed & Agility Peak',
      'Day 26: Game-Simulation Drills',
      'Day 27: Clutch Performance Drills',
      'Day 28: Conditioning & Recovery',
      'Day 29: Championship Prep',
      'Day 30: Gridiron Academy Final Challenge',
    ];
    return titles[(day - 1) % titles.length];
  }

  static String _titleArForDay(int day, String pos) {
    const titlesAr = [
      'اليوم 1: الجاهزية والأساسيات البدنية',
      'اليوم 2: خطوات القدمين وسرعة الاستجابة',
      'اليوم 3: الرشاقة والانفجار الجانبي',
      'اليوم 4: ميكانيكية المركز والدقة',
      'اليوم 5: انطلاقة التسارع والسرعة',
      'اليوم 6: التحمل واللياقة البدنية',
      'اليوم 7: مراجعة وإتقان الأسبوع الأول',
      'اليوم 8: تغيير الاتجاه خاطف السرعة',
      'اليوم 9: التحكم بالكرة ودقة الأهداف',
      'اليوم 10: رسم المسارات والقطع الحاد',
      'اليوم 11: التمركز التكتيكي الذكي',
      'اليوم 12: الالتقاط العالي والأداء المتقن',
      'اليوم 13: المناورة والتغطية الدفاعية',
      'اليوم 14: تقييم الأداء للأسبوع الثاني',
      'اليوم 15: قوة الخطوة الأولى الانفجارية',
      'اليوم 16: ميكانيكية السرعة العالية',
      'اليوم 17: القراءة السريعة ورد الفعل',
      'اليوم 18: زوايا التتبع المتقدمة',
      'اليوم 19: الفترات المكثفة عالية الشدة',
      'اليوم 20: التعامل مع مواقف الضغط',
      'اليوم 21: النخبة - تقدم الأسبوع الثالث',
      'اليوم 22: إتقان التخطيط التكتيكي',
      'اليوم 23: تنفيذ الخطة الكاملة',
      'اليوم 24: قطع الكرات وحماية الكرة',
      'اليوم 25: قمة السرعة والرشاقة',
      'اليوم 26: محاكاة أجهزة المباراة الحقيقية',
      'اليوم 27: تمارين اللحظات الحاسمة',
      'اليوم 28: الاستشفاء واللياقة المتكاملة',
      'اليوم 29: الاستعداد للبطولة',
      'اليوم 30: التحدي النهائي لأكاديمية كرة القدم الأمريكية',
    ];
    return titlesAr[(day - 1) % titlesAr.length];
  }

  static String _focusEnForDay(int day) {
    if (day <= 7) return 'Foundations & Athletic Base';
    if (day <= 14) return 'Position Mastery & Precision';
    if (day <= 21) return 'Explosive Power & Speed';
    return 'Game Simulation & Elite Execution';
  }

  static String _focusArForDay(int day) {
    if (day <= 7) return 'الأساسيات والقاعدة البدنية';
    if (day <= 14) return 'إتقان المركز ودقة التنفيذ';
    if (day <= 21) return 'القوة الانفجارية والسرعة';
    return 'محاكاة المباريات والأداء المتقدم';
  }
}
