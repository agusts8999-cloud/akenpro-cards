import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';

class AppLockService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString(AppConstants.lockModeKey);
    return mode != null && mode != LockMode.none.name;
  }

  Future<LockMode> getLockMode() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(AppConstants.lockModeKey);
    if (name == null) {
      final legacy = prefs.getBool(AppConstants.lockEnabledKey) ?? false;
      return legacy ? LockMode.resume : LockMode.none;
    }
    return LockMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => LockMode.none,
    );
  }

  Future<void> setLockMode(LockMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.lockModeKey, mode.name);
    await prefs.setBool(AppConstants.lockEnabledKey, mode != LockMode.none);
  }

  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.biometricEnabledKey) ?? true;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.biometricEnabledKey, enabled);
  }

  Future<bool> isPrivacyModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.privacyModeKey) ?? false;
  }

  Future<void> setPrivacyMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.privacyModeKey, enabled);
  }

  Future<bool> isDeviceAuthAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (e) {
      debugPrint('Device auth unavailable: $e');
      return false;
    }
  }

  Future<bool> canUseBiometric() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      final biometrics = await _auth.getAvailableBiometrics();
      return biometrics.isNotEmpty;
    } catch (e) {
      debugPrint('Biometric check failed: $e');
      return false;
    }
  }

  Future<bool> authenticate({
    String localizedReason = 'Buka kunci AkenPro Cards',
    bool biometricOnly = false,
  }) async {
    try {
      if (!await _auth.isDeviceSupported()) {
        debugPrint('LocalAuth: device not supported');
        return false;
      }

      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          biometricOnly: biometricOnly,
          stickyAuth: true,
          useErrorDialogs: true,
          sensitiveTransaction: false,
        ),
      );
    } catch (e, st) {
      debugPrint('LocalAuth error: $e\n$st');
      return false;
    }
  }

  Future<bool> authenticateWithDeviceCredential({
    String localizedReason = 'Buka kunci AkenPro Cards',
  }) {
    return authenticate(localizedReason: localizedReason, biometricOnly: false);
  }

  Future<bool> authenticateWithBiometric({
    String localizedReason = 'Buka kunci AkenPro Cards',
  }) {
    return authenticate(localizedReason: localizedReason, biometricOnly: true);
  }

  Future<void> disableLock() async {
    await setLockMode(LockMode.none);
    await setBiometricEnabled(false);
  }

  bool shouldLockOnResume(LockMode mode) {
    return mode == LockMode.resume;
  }

  bool shouldLockOnStartup(LockMode mode) {
    return mode == LockMode.startup;
  }

  bool shouldLockOnIdle(LockMode mode, Duration idle) {
    switch (mode) {
      case LockMode.idle1Min:
        return idle >= const Duration(minutes: 1);
      case LockMode.idle5Min:
        return idle >= const Duration(minutes: 5);
      default:
        return false;
    }
  }
}
