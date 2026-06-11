import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _prosperityMode = false;
  int _prosperityInterval = 30;
  String _ttsLanguage = 'id-ID';
  bool _lockEnabled = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final lock = ref.read(appLockServiceProvider);
    setState(() {
      _lockEnabled = false; // loaded async below
    });
    final enabled = await lock.isLockEnabled();
    final bio = await lock.isBiometricEnabled();
    if (mounted) {
      setState(() {
        _lockEnabled = enabled;
        _biometricEnabled = bio;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedules = ref.watch(schedulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('Reminder Center', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Default: 06:00, 12:00, 18:00, 22:00'),
          ),
          schedules.when(
            data: (list) => Column(
              children: list.map((s) {
                return SwitchListTile(
                  title: Text(s.reminderTime),
                  subtitle: const Text('Waktunya membaca Goal Card Anda.'),
                  value: s.enabled,
                  onChanged: (v) async {
                    await ref.read(scheduleRepositoryProvider).toggleEnabled(s.id, v);
                    await ref.read(notificationServiceProvider).scheduleAllReminders();
                    ref.invalidate(schedulesProvider);
                  },
                );
              }).toList(),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Prosperity Mode'),
            subtitle: const Text('Afirmasi otomatis berkala'),
            value: _prosperityMode,
            onChanged: (v) async {
              setState(() => _prosperityMode = v);
              await ref.read(notificationServiceProvider).setProsperityMode(v, intervalMinutes: _prosperityInterval);
            },
          ),
          ListTile(
            title: const Text('Interval Prosperity Mode'),
            trailing: DropdownButton<int>(
              value: _prosperityInterval,
              items: const [
                DropdownMenuItem(value: 15, child: Text('15 menit')),
                DropdownMenuItem(value: 30, child: Text('30 menit')),
                DropdownMenuItem(value: 60, child: Text('60 menit')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                setState(() => _prosperityInterval = v);
                if (_prosperityMode) {
                  await ref.read(notificationServiceProvider).setProsperityMode(true, intervalMinutes: v);
                }
              },
            ),
          ),
          const Divider(),
          const ListTile(
            title: Text('Suara Afirmasi', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Suara Master — pria berumur, intonasi berat'),
          ),
          ListTile(
            title: const Text('Bahasa Suara'),
            trailing: DropdownButton<String>(
              value: _ttsLanguage,
              items: const [
                DropdownMenuItem(value: 'id-ID', child: Text('Indonesia')),
                DropdownMenuItem(value: 'en-US', child: Text('English')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                setState(() => _ttsLanguage = v);
                await ref.read(ttsServiceProvider).setLanguage(v);
              },
            ),
          ),
          ListTile(
            title: const Text('Dengarkan Contoh Suara Master'),
            subtitle: const Text('Preview intonasi afirmasi'),
            trailing: const Icon(Icons.play_circle_outline),
            onTap: () => ref.read(ttsServiceProvider).previewMasterVoice(),
          ),
          ListTile(
            title: const Text('Halaman Suara Afirmasi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/affirmations/voice'),
          ),
          const Divider(),
          ListTile(
            title: const Text('App Lock'),
            subtitle: Text(_lockEnabled ? 'Aktif' : 'Nonaktif'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/lock'),
          ),
          if (_lockEnabled)
            SwitchListTile(
              title: const Text('Biometric Authentication'),
              value: _biometricEnabled,
              onChanged: (v) async {
                await ref.read(appLockServiceProvider).setBiometricEnabled(v);
                setState(() => _biometricEnabled = v);
              },
            ),
          const Divider(),
          ListTile(
            title: const Text('Audio Affirmation'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/audio'),
          ),
          const Divider(),
          const ListTile(
            title: Text('Premium Features V2'),
            subtitle: Text('Cloud Sync, AI Coach, Export PDF - Coming Soon'),
          ),
          const ListTile(
            title: Text('About'),
            subtitle: Text('${AppConstants.appName}\n${AppConstants.tagline}'),
          ),
        ],
      ),
    );
  }
}
