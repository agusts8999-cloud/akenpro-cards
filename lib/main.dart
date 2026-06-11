import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/routes/app_router.dart';
import 'package:akenpro_cards/core/theme/app_theme.dart';
import 'package:akenpro_cards/core/widgets/app_logo.dart';
import 'package:akenpro_cards/features/settings/presentation/app_lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await DatabaseHelper.instance.database;
  runApp(const ProviderScope(child: AkenProCardsApp()));
}

class AkenProCardsApp extends ConsumerStatefulWidget {
  const AkenProCardsApp({super.key});

  @override
  ConsumerState<AkenProCardsApp> createState() => _AkenProCardsAppState();
}

class _AkenProCardsAppState extends ConsumerState<AkenProCardsApp>
    with WidgetsBindingObserver {
  bool _initialized = false;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Tampilkan UI secepat mungkin — jangan blokir di service berat.
    final lockEnabled = await ref.read(appLockServiceProvider).isLockEnabled();
    if (mounted) {
      setState(() {
        _initialized = true;
        _locked = lockEnabled;
      });
    }

    // Inisialisasi service berat di background setelah UI tampil.
    unawaited(_initBackgroundServices());
  }

  Future<void> _initBackgroundServices() async {
    await _safeInit('tts', () => ref.read(ttsServiceProvider).initialize());
    await _safeInit('widget', () => ref.read(widgetServiceProvider).initialize());
    await _safeInit(
      'notifications',
      () => ref.read(notificationServiceProvider).initialize(),
    );
    // Audio background di-init saat user buka halaman Audio, bukan di startup.
  }

  Future<void> _safeInit(String name, Future<void> Function() action) async {
    try {
      await action().timeout(const Duration(seconds: 8));
    } catch (e, st) {
      debugPrint('Init $name skipped: $e\n$st');
    }
  }

  Future<void> _unlock() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AppLockScreen(isUnlockMode: true),
      ),
    );
    if (result == true && mounted) {
      setState(() => _locked = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appLockServiceProvider).isLockEnabled().then((enabled) {
        if (enabled && mounted) setState(() => _locked = true);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppLogo(size: 160, showTagline: true),
                SizedBox(height: 32),
                CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      );
    }

    if (_locked) {
      return MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppLogo(size: 100),
                    SizedBox(height: 24),
                    Icon(Icons.lock_outline, size: 48),
                    SizedBox(height: 12),
                    Text('AkenPro Cards Terkunci'),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
