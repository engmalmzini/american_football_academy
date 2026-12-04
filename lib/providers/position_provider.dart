import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/position_keys.dart';
import '../services/local_training_progress_service.dart';
import 'training_format_provider.dart';

final positionProvider = StateNotifierProvider<PositionNotifier, String>((ref) {
  final format = ref.watch(trainingFormatProvider);
  return PositionNotifier(format);
});

class PositionNotifier extends StateNotifier<String> {
  final String format;
  final LocalTrainingProgressService _service = LocalTrainingProgressService();

  static const storageKey = LocalTrainingProgressService.keyPosition;

  PositionNotifier(this.format) : super(PositionKeys.qb) {
    _loadPosition();
  }

  Future<void> _loadPosition() async {
    final pos = await _service.getPosition(format);
    state = PositionKeys.normalize(pos, format: format);
  }

  Future<void> setPosition(String newPosition) async {
    final norm = PositionKeys.normalize(newPosition, format: format);
    state = norm;
    await _service.setPosition(norm);
  }

  Future<void> reset() async {
    state = PositionKeys.qb;
    await _service.setPosition(PositionKeys.qb);
  }
}
