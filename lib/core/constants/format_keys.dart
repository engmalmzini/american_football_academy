class FormatKeys {
  FormatKeys._();

  static const String tackle = 'tackle';
  static const String flag = 'flag';

  static const List<String> all = [tackle, flag];

  static String normalize(String? value) {
    if (value == null || value.isEmpty) return flag;
    if (all.contains(value)) return value;
    if (value.contains('tackle') || value.contains('تاكل')) return tackle;
    return flag;
  }
}
