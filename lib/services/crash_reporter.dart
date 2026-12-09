import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_info.dart';

/// يسجّل أخطاء Dart في Crashlytics وفي Firestore (`gridiron_app_errors`).
/// أخطاء iOS/Android الأصلية يلتقطها Crashlytics من الـ SDK.
class CrashReporter {
  CrashReporter._();

  static bool _crashlyticsReady = false;
  static final Map<String, DateTime> _recent = {};
  static const _dedupeWindow = Duration(minutes: 2);

  static Future<void> install() async {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      record(
        details.exception,
        details.stack ?? StackTrace.current,
        fatal: true,
        reason: 'flutter.${details.library ?? 'framework'}',
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      record(error, stack, fatal: true, reason: 'platform');
      return true;
    };

    ErrorWidget.builder = (details) {
      record(
        details.exception,
        details.stack ?? StackTrace.current,
        fatal: false,
        reason: 'widget',
      );
      return const _CrashFallback();
    };

    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        !kDebugMode,
      );
      _crashlyticsReady = !kDebugMode;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseCrashlytics.instance.setUserIdentifier(user.uid);
      }
    } catch (e, st) {
      debugPrint('Crashlytics install failed: $e\n$st');
    }
  }

  static void record(
    Object error,
    StackTrace stack, {
    bool fatal = false,
    String? reason,
  }) {
    final now = DateTime.now();
    final key = '${fatal ? 1 : 0}|${reason ?? ''}|$error';
    final last = _recent[key];
    if (last != null && now.difference(last) < _dedupeWindow) return;
    _recent[key] = now;
    if (_recent.length > 80) {
      _recent.removeWhere((_, t) => now.difference(t) > _dedupeWindow);
    }

    if (_crashlyticsReady) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: fatal,
          reason: reason,
        ),
      );
    }
    unawaited(
      _writeFirestore(error, stack, fatal: fatal, reason: reason, at: now),
    );
  }

  static Future<void> _writeFirestore(
    Object error,
    StackTrace stack, {
    required bool fatal,
    required String? reason,
    required DateTime at,
  }) async {
    if (Firebase.apps.isEmpty) return;
    try {
      final user = FirebaseAuth.instance.currentUser;
      final message = _clip(error.toString(), 1800);
      if (message.isEmpty) return;
      await FirebaseFirestore.instance.collection('gridiron_app_errors').add({
        'reason': message,
        'fatal': fatal,
        'source': _clip(reason ?? 'app', 60),
        'stackTrace': _clip(stack.toString(), 2500),
        'appVersion': AppInfo.appVersion,
        'platform': defaultTargetPlatform.name,
        'os': Platform.operatingSystem,
        'uid': user?.uid,
        'clientAt': at.toUtc().toIso8601String(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('CrashReporter firestore write failed: $e');
    }
  }

  static String _clip(String value, int max) {
    if (value.length <= max) return value;
    return value.substring(0, max);
  }
}

class _CrashFallback extends StatelessWidget {
  const _CrashFallback();

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: Color(0xFF0B1220),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Something went wrong. Go back and try again.\n'
              'حصل خطأ. ارجع وحاول مرة ثانية.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
            ),
          ),
        ),
      ),
    );
  }
}
