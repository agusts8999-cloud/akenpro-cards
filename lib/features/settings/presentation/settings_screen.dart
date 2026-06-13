import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _prosperityMode = false;
  bool _miracleMode = false;
  bool _focusMode = false;
  bool _smartReminder = false;
  bool _privacyMode = false;
  int _prosperityInterval = 30;
  int _miracleFrequency = 3;
  String _vibrationPattern = 'medium';
  LockMode _lockMode = LockMode.none;
  String _ttsLanguage = 'id-ID';
  bool _devPremium = false;
  int _versionTapCount = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final lock = ref.read(appLockServiceProvider);
    final mode = await lock.getLockMode();
    final devPremium = prefs.getBool(AppConstants.devPremiumKey) ?? false;
    if (mounted) {
      setState(() {
        _lockMode = mode;
        _prosperityMode = prefs.getBool(AppConstants.prosperityModeKey) ?? false;
        _miracleMode = prefs.getBool(AppConstants.miracleModeKey) ?? false;
        _focusMode = prefs.getBool(AppConstants.focusModeKey) ?? false;
        _smartReminder = prefs.getBool(AppConstants.smartReminderKey) ?? false;
        _privacyMode = prefs.getBool(AppConstants.privacyModeKey) ?? false;
        _prosperityInterval = prefs.getInt(AppConstants.prosperityIntervalKey) ?? 30;
        _miracleFrequency = prefs.getInt(AppConstants.miracleFrequencyKey) ?? 3;
        _vibrationPattern = prefs.getString(AppConstants.vibrationPatternKey) ?? 'medium';
        _devPremium = devPremium;
      });
    }
  }

  Future<void> _setLocale(Locale locale) async {
    await ref.read(localeProvider.notifier).setLocale(locale);
    await ref.read(notificationServiceProvider).onLocaleChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final schedules = ref.watch(schedulesProvider);
    final locale = ref.watch(localeProvider);
    final isPremium = ref.watch(isPremiumProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.language, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(locale.languageCode == 'id' ? l10n.languageIndonesian : l10n.languageEnglish),
          ),
          RadioListTile<Locale>(
            title: Text(l10n.languageIndonesian),
            value: const Locale('id'),
            groupValue: locale,
            onChanged: (v) => _setLocale(v!),
          ),
          RadioListTile<Locale>(
            title: Text(l10n.languageEnglish),
            value: const Locale('en'),
            groupValue: locale,
            onChanged: (v) => _setLocale(v!),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.reminderCenter, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(l10n.reminderDefaultTimes),
          ),
          schedules.when(
            data: (list) => Column(
              children: list.map((s) {
                return SwitchListTile(
                  title: Text(s.reminderTime),
                  subtitle: Text(l10n.reminderGoalCard),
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
          SwitchListTile(
            title: Text(l10n.smartReminder),
            subtitle: Text(l10n.smartReminderDesc),
            value: _smartReminder,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(AppConstants.smartReminderKey, v);
              setState(() => _smartReminder = v);
              await ref.read(notificationServiceProvider).scheduleAllReminders();
            },
          ),
          SwitchListTile(
            title: Text(l10n.focusMode),
            subtitle: Text(l10n.focusModeDesc),
            value: _focusMode,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(AppConstants.focusModeKey, v);
              setState(() => _focusMode = v);
              await ref.read(notificationServiceProvider).scheduleAllReminders();
            },
          ),
          ListTile(
            title: Text(l10n.vibrationPattern),
            trailing: DropdownButton<String>(
              value: _vibrationPattern,
              items: [
                DropdownMenuItem(value: 'short', child: Text(l10n.vibrationShort)),
                DropdownMenuItem(value: 'medium', child: Text(l10n.vibrationMedium)),
                DropdownMenuItem(value: 'strong', child: Text(l10n.vibrationStrong)),
                DropdownMenuItem(value: 'custom', child: Text(l10n.vibrationCustom)),
              ],
              onChanged: (v) async {
                if (v == null) return;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(AppConstants.vibrationPatternKey, v);
                setState(() => _vibrationPattern = v);
                await ref.read(notificationServiceProvider).scheduleAllReminders();
              },
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: Text(l10n.prosperityMode),
            subtitle: Text(l10n.prosperityModeDesc),
            value: _prosperityMode,
            onChanged: (v) async {
              setState(() => _prosperityMode = v);
              await ref.read(notificationServiceProvider).setProsperityMode(v, intervalMinutes: _prosperityInterval);
            },
          ),
          SwitchListTile(
            title: Text(l10n.miracleMode),
            subtitle: Text(l10n.miracleModeDesc),
            value: _miracleMode,
            onChanged: (v) async {
              if (!isPremium && v) {
                context.push('/paywall');
                return;
              }
              setState(() => _miracleMode = v);
              await ref.read(notificationServiceProvider).setMiracleMode(v, frequency: _miracleFrequency);
            },
          ),
          if (_miracleMode)
            ListTile(
              title: Text(l10n.miracleFrequency),
              trailing: DropdownButton<int>(
                value: _miracleFrequency,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1x')),
                  DropdownMenuItem(value: 3, child: Text('3x')),
                  DropdownMenuItem(value: 5, child: Text('5x')),
                  DropdownMenuItem(value: 10, child: Text('10x')),
                ],
                onChanged: (v) async {
                  if (v == null) return;
                  setState(() => _miracleFrequency = v);
                  await ref.read(notificationServiceProvider).setMiracleMode(true, frequency: v);
                },
              ),
            ),
          const Divider(),
          ListTile(
            title: Text(l10n.lockMode, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          ...LockMode.values.map((mode) {
            String label;
            switch (mode) {
              case LockMode.none:
                label = l10n.lockModeNone;
              case LockMode.startup:
                label = l10n.lockModeStartup;
              case LockMode.idle1Min:
                label = l10n.lockModeIdle1;
              case LockMode.idle5Min:
                label = l10n.lockModeIdle5;
              case LockMode.resume:
                label = l10n.lockModeResume;
            }
            return RadioListTile<LockMode>(
              title: Text(label),
              value: mode,
              groupValue: _lockMode,
              onChanged: (v) async {
                if (v == null) return;
                await ref.read(appLockServiceProvider).setLockMode(v);
                setState(() => _lockMode = v);
              },
            );
          }),
          SwitchListTile(
            title: Text(l10n.privacyMode),
            subtitle: Text(l10n.privacyModeDesc),
            value: _privacyMode,
            onChanged: (v) async {
              await ref.read(appLockServiceProvider).setPrivacyMode(v);
              await ref.read(privacyServiceProvider).setPrivacyMode(v);
              setState(() => _privacyMode = v);
            },
          ),
          ListTile(
            title: Text(l10n.appLock),
            subtitle: Text(_lockMode == LockMode.none ? l10n.appLockInactive : l10n.appLockActive),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/lock'),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.voiceLanguage),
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
            title: Text(l10n.affirmationVoicePage),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/affirmations/voice'),
          ),
          ListTile(
            title: Text(l10n.audioAffirmation),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/audio'),
          ),
          if (!isPremium)
            ListTile(
              title: Text(l10n.premiumFeatures),
              subtitle: Text(l10n.upgradeNow),
              trailing: const Icon(Icons.star, color: Colors.amber),
              onTap: () => context.push('/paywall'),
            ),
          ListTile(
            title: Text(l10n.cloudSync),
            subtitle: Text(l10n.comingSoon),
          ),
          ListTile(
            title: Text(l10n.aiCoach),
            subtitle: Text(l10n.comingSoon),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.about),
            subtitle: Text('${l10n.appName}\n${l10n.tagline}'),
            onTap: () {
              _versionTapCount++;
              if (_versionTapCount >= 7) {
                _versionTapCount = 0;
                _toggleDevPremium();
              }
            },
          ),
          if (_devPremium || AppConstants.isDevMode)
            SwitchListTile(
              title: Text(l10n.developerMode),
              subtitle: const Text('Premium toggle for testing'),
              value: _devPremium,
              onChanged: (v) => _toggleDevPremium(forced: v),
            ),
        ],
      ),
    );
  }

  Future<void> _toggleDevPremium({bool? forced}) async {
    final next = forced ?? !_devPremium;
    await ref.read(premiumServiceProvider).setDevPremium(next);
    setState(() => _devPremium = next);
    ref.invalidate(isPremiumProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(next ? 'Premium ON (dev)' : 'Premium OFF (dev)')),
      );
    }
  }
}
