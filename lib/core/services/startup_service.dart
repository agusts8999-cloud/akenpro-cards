import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/services/app_lock_service.dart';
import 'package:akenpro_cards/core/services/locale_service.dart';
import 'package:akenpro_cards/core/services/privacy_service.dart';

enum StartupStepId {
  preparing,
  database,
  preferences,
  security,
  ready,
}

enum StartupStepStatus { pending, active, done, error }

class StartupStep {
  const StartupStep({
    required this.id,
    required this.status,
    this.errorMessage,
  });

  final StartupStepId id;
  final StartupStepStatus status;
  final String? errorMessage;

  StartupStep copyWith({
    StartupStepId? id,
    StartupStepStatus? status,
    String? errorMessage,
  }) {
    return StartupStep(
      id: id ?? this.id,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class StartupState {
  const StartupState({
    this.isReady = false,
    this.isRunning = false,
    this.fatalError,
    this.steps = const [],
    this.onboardingDone = true,
    this.shouldLockOnStartup = false,
  });

  final bool isReady;
  final bool isRunning;
  final String? fatalError;
  final List<StartupStep> steps;
  final bool onboardingDone;
  final bool shouldLockOnStartup;

  double get progress {
    if (steps.isEmpty) return 0;
    final done = steps.where((s) => s.status == StartupStepStatus.done).length;
    final hasActive = steps.any((s) => s.status == StartupStepStatus.active);
    return ((done + (hasActive ? 0.5 : 0)) / steps.length).clamp(0.0, 1.0);
  }

  StartupStep? get activeStep {
    for (final step in steps) {
      if (step.status == StartupStepStatus.active) return step;
    }
    return null;
  }

  StartupState copyWith({
    bool? isReady,
    bool? isRunning,
    String? fatalError,
    List<StartupStep>? steps,
    bool? onboardingDone,
    bool? shouldLockOnStartup,
    bool clearError = false,
  }) {
    return StartupState(
      isReady: isReady ?? this.isReady,
      isRunning: isRunning ?? this.isRunning,
      fatalError: clearError ? null : (fatalError ?? this.fatalError),
      steps: steps ?? this.steps,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      shouldLockOnStartup: shouldLockOnStartup ?? this.shouldLockOnStartup,
    );
  }
}

typedef StartupProgressCallback = void Function(StartupState state);

class StartupService {
  StartupService({
    required DatabaseHelper databaseHelper,
    required LocaleService localeService,
    required AppLockService appLockService,
    required PrivacyService privacyService,
  })  : _db = databaseHelper,
        _localeService = localeService,
        _appLockService = appLockService,
        _privacyService = privacyService;

  final DatabaseHelper _db;
  final LocaleService _localeService;
  final AppLockService _appLockService;
  final PrivacyService _privacyService;

  StartupState initialState() {
    const stepIds = [
      StartupStepId.preparing,
      StartupStepId.database,
      StartupStepId.preferences,
      StartupStepId.security,
      StartupStepId.ready,
    ];
    return StartupState(
      steps: stepIds
          .map((id) => StartupStep(id: id, status: StartupStepStatus.pending))
          .toList(),
    );
  }

  Future<StartupState> run(StartupProgressCallback onProgress) async {
    var state = initialState().copyWith(isRunning: true, clearError: true);
    onProgress(state);

    try {
      state = await _runStep(state, StartupStepId.preparing, onProgress, () async {
        await initializeDateFormatting('id_ID');
        await initializeDateFormatting('en_US');
      }, timeout: const Duration(seconds: 10));

      state = await _runStep(state, StartupStepId.database, onProgress, () async {
        await _db.initDatabase();
      }, timeout: const Duration(seconds: 30));

      state = await _runStep(state, StartupStepId.preferences, onProgress, () async {
        await _localeService.resolveLocale();
      }, timeout: const Duration(seconds: 10));

      var onboardingDone = true;
      var shouldLock = false;
      state = await _runStep(state, StartupStepId.security, onProgress, () async {
        final prefs = await SharedPreferences.getInstance();
        onboardingDone = prefs.getBool(AppConstants.onboardingDoneKey) ?? false;
        final lockMode = await _appLockService.getLockMode();
        shouldLock = _appLockService.shouldLockOnStartup(lockMode);
        if (await _appLockService.isPrivacyModeEnabled()) {
          await _privacyService.setPrivacyMode(true);
        }
      }, timeout: const Duration(seconds: 10));

      state = await _runStep(state, StartupStepId.ready, onProgress, () async {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }, timeout: const Duration(seconds: 5));

      state = state.copyWith(
        isReady: true,
        isRunning: false,
        onboardingDone: onboardingDone,
        shouldLockOnStartup: shouldLock,
        clearError: true,
      );
      onProgress(state);
      return state;
    } catch (e, st) {
      debugPrint('Startup failed: $e\n$st');
      final message = _friendlyError(e);
      state = state.copyWith(isRunning: false, fatalError: message);
      onProgress(state);
      return state;
    }
  }

  String _friendlyError(Object e) {
    final text = e.toString();
    if (text.contains('file is not a database') || text.contains('SQLCipher')) {
      return 'Database rusak atau dari versi lama. Tekan Coba Lagi untuk membuat database baru.';
    }
    if (text.contains('TimeoutException')) {
      return 'Proses terlalu lama. Periksa perangkat lalu coba lagi.';
    }
    return text;
  }

  Future<StartupState> _runStep(
    StartupState state,
    StartupStepId id,
    StartupProgressCallback onProgress,
    Future<void> Function() action, {
    required Duration timeout,
  }) async {
    state = _setStepStatus(state, id, StartupStepStatus.active);
    onProgress(state);
    try {
      await action().timeout(timeout);
      state = _setStepStatus(state, id, StartupStepStatus.done);
      onProgress(state);
      return state;
    } catch (e) {
      state = _setStepStatus(
        state,
        id,
        StartupStepStatus.error,
        errorMessage: e.toString(),
      );
      onProgress(state);
      rethrow;
    }
  }

  StartupState _setStepStatus(
    StartupState state,
    StartupStepId id,
    StartupStepStatus status, {
    String? errorMessage,
  }) {
    final steps = state.steps.map((step) {
      if (step.id == id) {
        return step.copyWith(status: status, errorMessage: errorMessage);
      }
      return step;
    }).toList();
    return state.copyWith(steps: steps);
  }
}
