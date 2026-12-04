import 'package:flutter/foundation.dart';

/// صلاحيات الأدمن — بدون كلمات مرور في التطبيق.
/// الحساب يُدار من Firebase Authentication فقط.
abstract final class AdminConfig {
  static const String username = 'acadima_admin';

  /// حساب الأدمن الأساسي — يسجّل بجوجل مثل أي مستخدم، ثم يظهر زر لوحة التحكم.
  static const String googleAdminEmail = 'n0599437261@gmail.com';

  /// حساب Firebase احتياطي (اسم المستخدم acadima_admin). أنشئه في Console.
  static const String firebaseEmail = 'acadima.admin@footballacadime.app';

  static const String localSessionToken = '__local_admin_session__';

  static const String configCollection = 'gridiron_app_config';
  static const String configDocId = 'settings';

  static bool isPrivilegedEmail(String? email) {
    if (email == null || email.trim().isEmpty) return false;
    final normalized = email.trim().toLowerCase();
    return normalized == googleAdminEmail.toLowerCase() ||
        normalized == firebaseEmail.toLowerCase();
  }
}

/// كود الشاشة المخفية يعمل في وضع التطوير فقط، لا يُشحن في نسخة المتجر.
bool isAdminAccessCode(String input) {
  if (kReleaseMode) return false;
  final cleaned = input
      .trim()
      .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e]'), '')
      .toLowerCase();
  const debugCode = String.fromEnvironment('ADMIN_DEBUG_CODE');
  if (debugCode.isEmpty) return false;
  return cleaned == debugCode.toLowerCase();
}
