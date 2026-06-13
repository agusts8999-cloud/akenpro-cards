import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/startup_service.dart';

final startupRefreshListenableProvider = Provider<StartupRefreshListenable>((ref) {
  final listenable = StartupRefreshListenable();
  ref.onDispose(listenable.dispose);
  return listenable;
});

class StartupRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final startupServiceProvider = Provider<StartupService>((ref) {
  return StartupService(
    databaseHelper: ref.watch(databaseProvider),
    localeService: ref.watch(localeServiceProvider),
    appLockService: ref.watch(appLockServiceProvider),
    privacyService: ref.watch(privacyServiceProvider),
  );
});

final startupProvider = StateNotifierProvider<StartupNotifier, StartupState>((ref) {
  return StartupNotifier(
    ref.watch(startupServiceProvider),
    ref.watch(startupRefreshListenableProvider),
  );
});

class StartupNotifier extends StateNotifier<StartupState> {
  StartupNotifier(this._service, this._refresh) : super(const StartupState()) {
    run();
  }

  final StartupService _service;
  final StartupRefreshListenable _refresh;

  Future<void> run() async {
    state = _service.initialState().copyWith(
      isRunning: true,
      clearError: true,
    );
    _refresh.refresh();
    state = await _service.run((updated) {
      state = updated;
      _refresh.refresh();
    });
    _refresh.refresh();
  }

  Future<void> retry() async {
    await DatabaseHelper.instance.reset();
    return run();
  }

  void markOnboardingDone() {
    state = state.copyWith(onboardingDone: true);
    _refresh.refresh();
  }
}
