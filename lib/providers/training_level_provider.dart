import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/training_levels.dart';
import '../services/local_training_progress_service.dart';

final trainingLevelProvider = StateNotifierProvider<TrainingLevelNotifier, String>((ref) {
  return TrainingLevelNotifier();
});

class TrainingLevelNotifier extends StateNotifier<String> {
  final LocalTrainingProgressService _service = LocalTrainingProgressService();

  static const storageKey = LocalTrainingProgressService.keyLevel;

  TrainingLevelNotifier() : super(TrainingLevels.beginnerKey) {
    _loadLevel();
  }

  Future<void> _loadLevel() async {
    final level = await _service.getLevel();
    state = level;
  }

  Future<void> setLevel(String newLevel) async {
    final norm = TrainingLevels.normalize(newLevel);
    state = norm;
    await _service.setLevel(norm);
  }

  Future<void> reset() async {
    state = TrainingLevels.defaultKey;
    await _service.setLevel(TrainingLevels.defaultKey);
  }
}
