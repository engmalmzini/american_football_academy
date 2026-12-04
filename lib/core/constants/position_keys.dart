import 'format_keys.dart';

class PositionKeys {
  PositionKeys._();

  // Offense
  static const qb = 'qb';
  static const wr = 'wr';
  static const rb = 'rb';
  static const ol = 'ol';
  static const te = 'te';

  // Defense
  static const dl = 'dl';
  static const lb = 'lb';
  static const cb = 'cb';
  static const s = 's';

  // Special Teams
  static const k = 'k';
  static const ret = 'ret';

  // Shared Athletic
  static const athletic = 'athletic';

  static const List<String> all = [
    qb, wr, rb, ol, te,
    dl, lb, cb, s,
    k, ret, athletic,
  ];

  /// Positions available for Flag Football (excludes heavy tackle-only OL/DL contact drills, replaces with Speed Rusher / Center)
  static const List<String> flagPositions = [
    qb, wr, rb, te, lb, cb, s, ret, athletic
  ];

  /// Positions available for Tackle Football
  static const List<String> tacklePositions = [
    qb, wr, rb, ol, te, dl, lb, cb, s, k, ret, athletic
  ];

  static List<String> positionsForFormat(String formatKey) {
    if (formatKey == FormatKeys.flag) {
      return flagPositions;
    }
    return tacklePositions;
  }

  static String normalize(String? value, {String format = FormatKeys.flag}) {
    if (value == null || value.isEmpty) return qb;
    final validList = positionsForFormat(format);
    if (validList.contains(value)) return value;
    if (all.contains(value)) {
      return validList.first;
    }
    return keyFromArabicLabel(value) ?? qb;
  }

  static String? keyFromArabicLabel(String position) {
    switch (position) {
      case 'صانع الألعاب':
      case 'كوارترباك':
        return qb;
      case 'المستلم الخارجي':
        return wr;
      case 'المهاجم الخلفي':
        return rb;
      case 'خط الهجوم':
        return ol;
      case 'المهاجم القريب':
        return te;
      case 'خط الدفاع':
        return dl;
      case 'ظهير الدفاع':
        return lb;
      case 'المدافع الخارجي':
        return cb;
      case 'الأمان':
        return s;
      case 'المسدد':
        return k;
      case 'مستلم الركلات':
        return ret;
      case 'إعداد بدني ورياضي شامل':
        return athletic;
      default:
        return null;
    }
  }
}
