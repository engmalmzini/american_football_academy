import 'dart:io';

import 'package:flutter/foundation.dart';

/// مفاتيح AdMob للإنتاج.
///
/// - Android App ID يجب أن يطابق `android/app/src/main/res/values/strings.xml`
/// - iOS App ID يجب أن يطابق `ios/Runner/Info.plist`
abstract final class AdMobConfig {
  static const String androidAppId =
      'ca-app-pub-4744876074298605~9658003670';
  static const String iosAppId =
      'ca-app-pub-4744876074298605~6696732175';

  static const String _androidBannerAdUnitId =
      'ca-app-pub-4744876074298605~9658003670';
  static const String _androidInterstitialAdUnitId =
      'ca-app-pub-4744876074298605/2797081852';
  static const String _androidRewardedAdUnitId =
      'ca-app-pub-4744876074298605/1372319543';
  static const String _androidNativeAdUnitId =
      'ca-app-pub-4744876074298605/6704537279';

  static const String _iosBannerAdUnitId =
      'ca-app-pub-4744876074298605/6010336461';
  static const String _iosInterstitialAdUnitId =
      'ca-app-pub-4744876074298605/9785929947';
  static const String _iosRewardedAdUnitId =
      'ca-app-pub-4744876074298605/2792100003';
  static const String _iosNativeAdUnitId =
      'ca-app-pub-4744876074298605/1890081870';

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String get bannerAdUnitId =>
      Platform.isIOS ? _iosBannerAdUnitId : _androidBannerAdUnitId;

  static String get interstitialAdUnitId =>
      Platform.isIOS ? _iosInterstitialAdUnitId : _androidInterstitialAdUnitId;

  static String get rewardedAdUnitId =>
      Platform.isIOS ? _iosRewardedAdUnitId : _androidRewardedAdUnitId;

  static String get nativeAdUnitId =>
      Platform.isIOS ? _iosNativeAdUnitId : _androidNativeAdUnitId;
}
