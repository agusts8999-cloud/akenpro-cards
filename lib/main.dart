import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/providers/startup_provider.dart';
import 'package:akenpro_cards/core/routes/app_router.dart';
import 'package:akenpro_cards/core/services/startup_service.dart';
import 'package:akenpro_cards/core/services/locale_service.dart';
import 'package:akenpro_cards/core/theme/app_theme.dart';
import 'package:akenpro_cards/features/settings/presentation/app_lock_screen.dart';
import 'package:akenpro_cards/features/splash/presentation/splash_screen.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AkenProCardsApp()));
}

class AkenProCardsApp extends ConsumerStatefulWidget {
  const AkenProCardsApp({super.key});

  @override
  ConsumerState<AkenProCardsApp> createState() => _AkenProCardsAppState();
}

class _AkenProCardsAppState extends ConsumerState<AkenProCardsApp>
    with WidgetsBindingObserver {
  bool _locked = false;
  bool _backgroundStarted = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _onStartupReady(StartupState startup) {
    if (startup.shouldLockOnStartup) {
      setState(() => _locked = true);
    }
    if (!_backgroundStarted) {
      _backgroundStarted = true;
      unawaited(_initBackgroundServices());
    }
  }

  Future<void> _initBackgroundServices() async {
    await _safeInit('cloud', () => ref.read(cloudServiceProvider).initialize());
    await _safeInit('tts', () => ref.read(ttsServiceProvider).initialize());
    await _safeInit('widget', () => ref.read(widgetServiceProvider).initialize());
    await _safeInit(
      'notifications',
      () => ref.read(notificationServiceProvider).initialize(),
    );

    ref.read(notificationServiceProvider).onNotificationTap = (response) {
      final payload = response.payload;
      if (payload == 'fullscreen_reminder' || payload == 'goal_card') {
        SharedPreferences.getInstance().then((prefs) {
          if (prefs.getBool(AppConstants.focusModeKey) == true) {
            rootNavigatorKey.currentContext?.push('/reminder/fullscreen');
          }
        });
      }
    };

    await ref.read(smartReminderServiceProvider).logActivity('app_open');
  }

  Future<void> _safeInit(String name, Future<void> Function() action) async {
    try {
      await action().timeout(const Duration(seconds: 8));
    } catch (e, st) {
      debugPrint('Init $name skipped: $e\n$st');
    }
  }

  void _onUnlocked() {
    if (mounted) setState(() => _locked = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    final startup = ref.read(startupProvider);
    if (!startup.isReady) return;

    final lockService = ref.read(appLockServiceProvider);
    final mode = await lockService.getLockMode();
    if (mode == LockMode.none) return;

    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      var shouldLock = lockService.shouldLockOnResume(mode);
      if (_pausedAt != null) {
        final idle = DateTime.now().difference(_pausedAt!);
        shouldLock = shouldLock || lockService.shouldLockOnIdle(mode, idle);
      }
      if (shouldLock && mounted) setState(() => _locked = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(startupProvider, (previous, next) {
      if (next.isReady && previous?.isReady != true) {
        _onStartupReady(next);
      }
    });

    if (_locked) {
      final locale = ref.watch(localeProvider);
      return MaterialApp(
        theme: AppTheme.dark,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: LocaleService.supportedLocales,
        home: AppLockScreen(
          isUnlockMode: true,
          onUnlocked: _onUnlocked,
        ),
      );
    }

    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LocaleService.supportedLocales,
      routerConfig: router,
      builder: (context, child) => child ?? const SplashScreen(),
    );
  }
}
