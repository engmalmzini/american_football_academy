/// بيانات دخول الأدمن — غيّر كلمة المرور قبل النشر.
abstract final class AdminConfig {
  static const String username = 'acadima_admin';
  static const String password = 'Acadima@Admin2026';

  /// حساب الأدمن الأساسي — يسجّل بجوجل مثل أي مستخدم، ثم يظهر زر لوحة التحكم.
  static const String googleAdminEmail = 'n0599437261@gmail.com';

  /// حساب Firebase احتياطي (اسم المستخدم acadima_admin).
  static const String firebaseEmail = 'acadima.admin@footballacadime.app';

  static const String localSessionToken = '__local_admin_session__';

  /// الكود السري في مربع بحث الشاشة البيضاء لفتح لوحة التحكم.
  static const String accessCode = 'acadima05975';

  static const String configCollection = 'gridiron_app_config';
  static const String configDocId = 'settings';

  static bool isPrivilegedEmail(String? email) {
    if (email == null || email.trim().isEmpty) return false;
    final normalized = email.trim().toLowerCase();
    return normalized == googleAdminEmail.toLowerCase() ||
        normalized == firebaseEmail.toLowerCase();
  }
}

bool isAdminAccessCode(String input) {
  final cleaned = input
      .trim()
      .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e]'), '')
      .toLowerCase();
  return cleaned == AdminConfig.accessCode.toLowerCase();
}
