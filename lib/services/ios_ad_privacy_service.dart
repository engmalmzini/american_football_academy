import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';

/// Handles iOS tracking permission before AdMob initialization.
abstract final class IosAdPrivacyService {
  static bool _handled = false;

  static Future<void> prepareIfNeeded() async {
    if (_handled || kIsWeb || !Platform.isIOS) return;
    _handled = true;

    try {
      final status =
          await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } catch (e, stack) {
      debugPrint('ATT request skipped: $e\n$stack');
    }
  }
}
