import '../../l10n/app_localizations.dart';

class TrainingLevels {
  TrainingLevels._();

  static const String beginnerKey = 'beginner';
  static const String intermediateKey = 'intermediate';
  static const String advancedKey = 'advanced';

  static const List<String> allKeys = [
    beginnerKey,
    intermediateKey,
    advancedKey,
  ];

  static const String defaultKey = beginnerKey;

  static String normalize(String? value) {
    if (value == null || value.isEmpty) return defaultKey;
    if (allKeys.contains(value)) return value;
    return defaultKey;
  }

  static String labelFor(String key, AppLocalizations l10n) =>
      l10n.trainingLevelLabel(key);

  static String descriptionFor(String key, AppLocalizations l10n) =>
      l10n.trainingLevelDescription(key);

  static String durationHintFor(String key, AppLocalizations l10n) =>
      l10n.trainingLevelDuration(key);
}
