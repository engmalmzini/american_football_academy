import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_remote_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/app_disabled_screen.dart';
import 'l10n/app_localizations.dart';
import 'models/app_config_model.dart';
import 'providers/app_config_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/training_format_provider.dart';
import 'providers/training_provider.dart';
import 'services/admob_service.dart';
import 'services/crash_reporter.dart';
import 'services/exercise_video_service.dart';
import 'services/fcm_service.dart';
import 'services/ios_ad_privacy_service.dart';

class GridironApp extends ConsumerStatefulWidget {
  const GridironApp({super.key});

  @override
  ConsumerState<GridironApp> createState() => _GridironAppState();
}

class _GridironAppState extends ConsumerState<GridironApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSilentVideoPrefetch();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _guarded('startup.fcmPermission', () async {
        await FcmService.requestPermission();
      });
      final lang = ref.read(localeProvider).languageCode;
      await _guarded(
        'startup.fcmLanguage',
        () => FcmService.syncLanguageTopic(lang),
      );
      if (!AppRemoteConfig.adsEnabled || AppRemoteConfig.appDisabled) return;
      await _guarded('startup.att', IosAdPrivacyService.prepareIfNeeded);
      await Future<void>.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      await _guarded('startup.admob', AdMobService.initialize);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startSilentVideoPrefetch();
    }
  }

  void _startSilentVideoPrefetch() {
    unawaited(
      _guarded(
        'videos.prefetch',
        ExerciseVideoService.startSilentSequentialDownload,
      ),
    );
  }

  Future<void> _guarded(String source, Future<void> Function() action) async {
    try {
      await action();
    } catch (e, st) {
      CrashReporter.record(e, st, fatal: false, reason: source);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appConfigProvider);
    ref.listen(authStateProvider, (previous, next) {
      next.whenData((user) {
        unawaited(FcmService.bindUser(user?.uid));
      });
    });
    ref.listen(positionProvider, (_, __) => _startSilentVideoPrefetch());
    ref.listen(trainingFormatProvider, (_, __) => _startSilentVideoPrefetch());
    ref.listen(trainingLevelProvider, (_, __) => _startSilentVideoPrefetch());
    ref.listen(localeProvider, (previous, next) {
      unawaited(FcmService.syncLanguageTopic(next.languageCode));
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid != null) {
        unawaited(
          ref.read(firestoreServiceProvider).updateUser(uid, {
            'preferredLanguage': next.languageCode,
          }),
        );
      }
    });
    ref.listen<AppConfigModel>(appConfigProvider, (previous, next) {
      if (next.appDisabled || !next.adsEnabled) {
        AdMobService.hideBanner();
      }
      if (!next.appDisabled && next.adsEnabled) {
        AdMobService.syncAdsState();
      }
    });

    final router = ref.watch(routerProvider);
    FcmService.attachRouter(router);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.forLanguage(locale.languageCode);
    final appConfig = ref.watch(appConfigProvider);

    if (appConfig.appDisabled) {
      return AppDisabledScreen(key: ValueKey(locale.languageCode));
    }

    return MaterialApp.router(
      title: l10n.appName,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
        Locale('es'),
        Locale('de'),
        Locale('it'),
        Locale('tr'),
        Locale('pt'),
        Locale('zh'),
        Locale('ko'),
        Locale('ja'),
        Locale('ru'),
        Locale('id'),
        Locale('hi'),
        Locale('vi'),
      ],
      builder: (context, child) {
        AppLocalizations.updateOverlay(locale);
        return Directionality(
          textDirection:
              locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
