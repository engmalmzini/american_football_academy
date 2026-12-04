import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/format_keys.dart';
import '../services/local_training_progress_service.dart';

final trainingFormatProvider = StateNotifierProvider<TrainingFormatNotifier, String>((ref) {
  return TrainingFormatNotifier();
});

class TrainingFormatNotifier extends StateNotifier<String> {
  final LocalTrainingProgressService _service = LocalTrainingProgressService();

  TrainingFormatNotifier() : super(FormatKeys.flag) {
    _loadFormat();
  }

  Future<void> _loadFormat() async {
    final format = await _service.getFormat();
    state = format;
  }

  Future<void> setFormat(String newFormat) async {
    final norm = FormatKeys.normalize(newFormat);
    state = norm;
    await _service.setFormat(norm);
  }
}
