/// مفاتيح AdMob — من https://admob.google.com
///
/// يجب أن يطابق [androidAppId] القيمة في
/// android/app/src/main/res/values/strings.xml
abstract final class AdMobConfig {
  static const String androidAppId =
      'ca-app-pub-4744876074298605~9658003670';

  /// بانر — أعلى شاشات التبويب الرئيسية
  static const String bannerAdUnitId =
      'ca-app-pub-4744876074298605~9658003670';

  /// بيني — بين التمارين وبعد إنهاء التمرين
  static const String interstitialAdUnitId =
      'ca-app-pub-4744876074298605/2797081852';

  /// بمكافأة — تمارين اختيارية
  static const String rewardedAdUnitId =
      'ca-app-pub-4744876074298605/1372319543';

  /// مدمج (Native) — صفحة التمارين وصفحات المحتوى
  static const String nativeAdUnitId =
      'ca-app-pub-4744876074298605/6704537279';
}
