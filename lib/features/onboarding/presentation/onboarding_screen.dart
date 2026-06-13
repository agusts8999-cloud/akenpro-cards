import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/database/seed_data.dart';
import 'package:akenpro_cards/core/models/goal_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/providers/startup_provider.dart';
import 'package:akenpro_cards/core/widgets/app_logo.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _step = 0;
  bool _disclaimerAccepted = false;
  String _goalCategory = SeedData.defaultGoal['category'] as String;
  final _nameController = TextEditingController(text: 'Pengguna');
  late final TextEditingController _goalTitleController;
  late final TextEditingController _goalContentController;
  final _selectedTimes = <String>{'06:00', '12:00', '18:00', '22:00'};

  @override
  void initState() {
    super.initState();
    _goalTitleController = TextEditingController(
      text: SeedData.defaultGoal['title'] as String,
    );
    _goalContentController = TextEditingController(
      text: SeedData.defaultGoal['content'] as String,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _goalTitleController.dispose();
    _goalContentController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingDoneKey, true);
    await prefs.setBool(AppConstants.disclaimerAcceptedKey, true);
    await ref.read(localeServiceProvider).setUserName(_nameController.text.trim());

    final now = DateTime.now();
    final title = _goalTitleController.text.trim();
    final content = _goalContentController.text.trim();
    if (title.isNotEmpty && content.isNotEmpty) {
      final repo = ref.read(goalRepositoryProvider);
      final existing = await repo.getFavorite();
      if (existing != null) {
        await repo.update(existing.copyWith(
          title: title,
          content: content,
          category: _goalCategory,
          isFavorite: true,
          updatedAt: now,
        ));
      } else {
        await repo.insert(GoalModel(
          id: 0,
          title: title,
          content: content,
          category: _goalCategory,
          createdAt: now,
          updatedAt: now,
          isFavorite: true,
        ));
      }
    }

    final scheduleRepo = ref.read(scheduleRepositoryProvider);
    final existing = await scheduleRepo.getAll();
    for (final s in existing) {
      await scheduleRepo.toggleEnabled(s.id, _selectedTimes.contains(s.reminderTime));
    }

    await ref.read(notificationServiceProvider).initialize();
    ref.read(startupProvider.notifier).markOnboardingDone();
    if (mounted) context.go('/');
  }

  void _next() {
    if (_step < 5) {
      setState(() => _step++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: (_step + 1) / 6),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _welcomeStep(l10n),
                  _goalStep(l10n),
                  _createGoalStep(l10n),
                  _scheduleStep(l10n),
                  _notificationStep(l10n),
                  _doneStep(l10n),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () {
                        setState(() => _step--);
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Text(l10n.back),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _canContinue() ? _next : null,
                    child: Text(_step == 5 ? l10n.finish : l10n.continueBtn),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canContinue() {
    if (_step == 0) return _disclaimerAccepted;
    if (_step == 2) {
      return _goalTitleController.text.trim().isNotEmpty &&
          _goalContentController.text.trim().isNotEmpty;
    }
    return true;
  }

  Widget _welcomeStep(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const AppLogo(size: 120, showTagline: true),
          const SizedBox(height: 24),
          Text(l10n.onboardingWelcome, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(l10n.onboardingWelcomeDesc, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Text(l10n.disclaimerTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(l10n.disclaimerText, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: _disclaimerAccepted,
            onChanged: (v) => setState(() => _disclaimerAccepted = v ?? false),
            title: Text(l10n.disclaimerAgree),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }

  Widget _goalStep(AppLocalizations l10n) {
    final options = [
      ('Financial', l10n.onboardingGoalFinancial),
      ('Business', l10n.onboardingGoalBusiness),
      ('Career', l10n.onboardingGoalCareer),
      ('Health', l10n.onboardingGoalHealth),
      ('Family', l10n.onboardingGoalFamily),
      ('Spiritual', l10n.onboardingGoalSpiritual),
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingGoal, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.title),
          ),
          const SizedBox(height: 16),
          ...options.map((o) => RadioListTile<String>(
                title: Text(o.$2),
                value: o.$1,
                groupValue: _goalCategory,
                onChanged: (v) => setState(() => _goalCategory = v!),
              )),
        ],
      ),
    );
  }

  Widget _createGoalStep(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingCreateGoal, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Contoh goal sudah diisi — silakan ubah judul dan isi sesuai impian Anda.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _goalTitleController,
            decoration: InputDecoration(labelText: l10n.title),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _goalContentController,
            decoration: InputDecoration(labelText: l10n.content),
            maxLines: 6,
          ),
        ],
      ),
    );
  }

  Widget _scheduleStep(AppLocalizations l10n) {
    const times = ['06:00', '12:00', '18:00', '22:00'];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingSchedule, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ...times.map((t) => CheckboxListTile(
                title: Text(t),
                value: _selectedTimes.contains(t),
                onChanged: (v) {
                  setState(() {
                    if (v == true) {
                      _selectedTimes.add(t);
                    } else {
                      _selectedTimes.remove(t);
                    }
                  });
                },
              )),
        ],
      ),
    );
  }

  Widget _notificationStep(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.notifications_active, size: 64),
          const SizedBox(height: 16),
          Text(l10n.onboardingNotifications, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(l10n.onboardingNotificationsDesc, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              await ref.read(notificationServiceProvider).initialize();
            },
            icon: const Icon(Icons.notifications),
            label: Text(l10n.onboardingNotifications),
          ),
        ],
      ),
    );
  }

  Widget _doneStep(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_outline, size: 80),
          const SizedBox(height: 16),
          Text(l10n.onboardingDone, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(l10n.onboardingDoneDesc, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
