import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'app.dart';
import 'firebase_options.dart';
import 'providers/locale_provider.dart';
import 'services/crash_reporter.dart';
import 'services/exercise_video_service.dart';
import 'services/fcm_service.dart';

Future<void> main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await _boot();
    } catch (e, st) {
      CrashReporter.record(e, st, fatal: true, reason: 'boot');
    }
  }, (error, stack) {
    CrashReporter.record(error, stack, fatal: true, reason: 'zone');
  });
}

Future<void> _boot() async {
  timeago.setLocaleMessages('ar', timeago.ArMessages());
  timeago.setLocaleMessages('en', timeago.EnMessages());
  timeago.setLocaleMessages('fr', timeago.FrMessages());
  timeago.setLocaleMessages('es', timeago.EsMessages());
  timeago.setLocaleMessages('de', timeago.DeMessages());
  timeago.setLocaleMessages('it', timeago.ItMessages());
  timeago.setLocaleMessages('tr', timeago.TrMessages());
  timeago.setLocaleMessages('pt', timeago.PtBrMessages());
  timeago.setLocaleMessages('zh', timeago.ZhCnMessages());
  timeago.setLocaleMessages('ko', timeago.KoMessages());
  timeago.setLocaleMessages('ja', timeago.JaMessages());
  timeago.setLocaleMessages('ru', timeago.RuMessages());
  timeago.setLocaleMessages('id', timeago.IdMessages());
  timeago.setLocaleMessages('hi', timeago.HiMessages());
  timeago.setLocaleMessages('vi', timeago.ViMessages());

  await _ensureFirebase();
  await CrashReporter.install();

  String? savedLocaleCode;
  try {
    final prefs = await SharedPreferences.getInstance();
    savedLocaleCode = prefs.getString(LocaleNotifier.storageKey);
  } catch (e, st) {
    CrashReporter.record(e, st, fatal: false, reason: 'startup.prefs');
  }
  final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
  final preloadedLocale = LocaleNotifier.resolveInitialLocale(
    savedLocaleCode,
    systemLocale,
  );

  runApp(
    ProviderScope(
      overrides: [
        localeProvider.overrideWith(
          (ref) => LocaleNotifier.preloaded(preloadedLocale),
        ),
      ],
      child: const GridironApp(),
    ),
  );

  unawaited(_guarded('startup.fcm', FcmService.initialize));
  unawaited(_guarded('startup.videos', ExerciseVideoService.init));
}

Future<void> _guarded(String source, Future<void> Function() action) async {
  try {
    await action();
  } catch (e, st) {
    CrashReporter.record(e, st, fatal: false, reason: source);
  }
}

Future<void> _ensureFirebase() async {
  final expected = DefaultFirebaseOptions.currentPlatform;
  try {
    if (Firebase.apps.isNotEmpty) {
      final existing = Firebase.app();
      if (existing.options.projectId != expected.projectId) {
        debugPrint(
          'Firebase was on ${existing.options.projectId}, switching to ${expected.projectId}',
        );
        await existing.delete();
      }
    }
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: expected);
    }
    debugPrint('Firebase project: ${Firebase.app().options.projectId}');
  } catch (e, st) {
    debugPrint('Firebase main initialization info: $e\n$st');
    if (Firebase.apps.isEmpty) {
      try {
        await Firebase.initializeApp(options: expected);
      } catch (e2, st2) {
        debugPrint('Firebase retry failed: $e2\n$st2');
        CrashReporter.record(e2, st2, fatal: false, reason: 'startup.firebase');
      }
    }
  }
}
