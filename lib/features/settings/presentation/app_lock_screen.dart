import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/widgets/app_logo.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key, this.isUnlockMode = false});

  final bool isUnlockMode;

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSettingPin = false;
  String? _error;
  bool _canUseBiometric = false;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    final can = await ref.read(appLockServiceProvider).canUseBiometric();
    if (mounted) setState(() => _canUseBiometric = can);
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    final lock = ref.read(appLockServiceProvider);
    final valid = await lock.verifyPin(_pinController.text);
    if (valid && mounted) {
      if (widget.isUnlockMode) {
        context.pop(true);
      } else {
        context.pop();
      }
      return;
    }
    setState(() => _error = 'PIN salah');
  }

  Future<void> _setPin() async {
    if (_pinController.text.length < 4) {
      setState(() => _error = 'PIN minimal 4 digit');
      return;
    }
    if (_pinController.text != _confirmController.text) {
      setState(() => _error = 'PIN tidak cocok');
      return;
    }
    await ref.read(appLockServiceProvider).setPin(_pinController.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('App Lock diaktifkan')),
      );
      context.pop();
    }
  }

  Future<void> _biometricUnlock() async {
    final success = await ref.read(appLockServiceProvider).authenticateWithBiometric();
    if (success && mounted) {
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isUnlockMode ? 'Buka Kunci' : 'App Lock'),
        automaticallyImplyLeading: !widget.isUnlockMode,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const AppLogo(size: 80),
            const SizedBox(height: 16),
            const Icon(Icons.lock_outline, size: 48, color: AppColors.primary),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            TextField(
              controller: _pinController,
              decoration: const InputDecoration(labelText: 'PIN'),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
            ),
            if (_isSettingPin) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _confirmController,
                decoration: const InputDecoration(labelText: 'Konfirmasi PIN'),
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
              ),
            ],
            const SizedBox(height: 24),
            if (widget.isUnlockMode) ...[
              FilledButton(
                onPressed: _unlock,
                child: const Text('Buka'),
              ),
              if (_canUseBiometric) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _biometricUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Gunakan Biometric'),
                ),
              ],
            ] else ...[
              FilledButton(
                onPressed: _isSettingPin ? _setPin : _unlock,
                child: Text(_isSettingPin ? 'Simpan PIN' : 'Verifikasi PIN'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => setState(() => _isSettingPin = !_isSettingPin),
                child: Text(_isSettingPin ? 'Batal Set PIN' : 'Atur PIN Baru'),
              ),
              TextButton(
                onPressed: () async {
                  await ref.read(appLockServiceProvider).disableLock();
                  if (mounted) context.pop();
                },
                child: const Text('Nonaktifkan App Lock', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
