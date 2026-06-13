import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/widgets/app_logo.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({
    super.key,
    this.isUnlockMode = false,
    this.onUnlocked,
  });

  final bool isUnlockMode;
  final VoidCallback? onUnlocked;

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  String? _error;
  bool _canUseBiometric = false;
  bool _canUseDeviceAuth = false;
  bool _busy = false;
  bool _autoTriggered = false;

  @override
  void initState() {
    super.initState();
    _refreshAvailability();
    if (widget.isUnlockMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoUnlockOnce());
    }
  }

  Future<void> _refreshAvailability() async {
    final service = ref.read(appLockServiceProvider);
    final device = await service.isDeviceAuthAvailable();
    final biometric = await service.canUseBiometric();
    if (mounted) {
      setState(() {
        _canUseDeviceAuth = device;
        _canUseBiometric = biometric;
      });
    }
  }

  Future<void> _autoUnlockOnce() async {
    if (_autoTriggered || !widget.isUnlockMode) return;
    _autoTriggered = true;
    await _deviceCredentialUnlock(silent: true);
  }

  void _completeUnlock() {
    if (!mounted) return;
    if (widget.onUnlocked != null) {
      widget.onUnlocked!();
    } else if (context.canPop()) {
      context.pop(true);
    }
  }

  Future<void> _deviceCredentialUnlock({bool silent = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      if (!silent) _error = null;
    });

    final l10n = AppLocalizations.of(context)!;
    final success = await ref.read(appLockServiceProvider).authenticateWithDeviceCredential(
          localizedReason: l10n.unlock,
        );

    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!success && !silent) {
        _error = _canUseDeviceAuth
            ? 'Autentikasi dibatalkan atau gagal. Tap tombol di bawah untuk coba lagi.'
            : 'Atur PIN/pola/password layar di pengaturan perangkat terlebih dahulu.';
      }
    });

    if (success) _completeUnlock();
  }

  Future<void> _biometricUnlock() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final l10n = AppLocalizations.of(context)!;
    final success = await ref.read(appLockServiceProvider).authenticateWithBiometric(
          localizedReason: l10n.unlock,
        );

    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!success) _error = 'Sidik jari gagal atau dibatalkan.';
    });

    if (success) _completeUnlock();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: widget.isUnlockMode
          ? null
          : AppBar(
              title: Text(l10n.appLock),
            ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const AppLogo(size: 80),
              const SizedBox(height: 16),
              Icon(Icons.lock_outline, size: 48, color: AppColors.primary),
              const SizedBox(height: 12),
              Text(
                widget.isUnlockMode ? l10n.appLocked : l10n.appLock,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.useDeviceCredential,
                style: const TextStyle(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.error), textAlign: TextAlign.center),
              ],
              const Spacer(),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: CircularProgressIndicator(),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy || !_canUseDeviceAuth ? null : () => _deviceCredentialUnlock(),
                  icon: const Icon(Icons.lock_open),
                  label: Text(l10n.unlockApp),
                ),
              ),
              if (_canUseBiometric) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _biometricUnlock,
                    icon: const Icon(Icons.fingerprint),
                    label: Text(l10n.useBiometric),
                  ),
                ),
              ],
              if (!_canUseDeviceAuth) ...[
                const SizedBox(height: 16),
                const Text(
                  'Perangkat belum memiliki kunci layar (PIN/pola/password). Aktifkan di Pengaturan Android.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
              if (!widget.isUnlockMode) ...[
                const SizedBox(height: 24),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          await ref.read(appLockServiceProvider).disableLock();
                          if (mounted) _completeUnlock();
                        },
                  child: Text(l10n.disableAppLock, style: const TextStyle(color: AppColors.error)),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
