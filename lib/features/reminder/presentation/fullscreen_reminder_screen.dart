import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/widgets/gold_card.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class FullscreenReminderScreen extends ConsumerStatefulWidget {
  const FullscreenReminderScreen({super.key});

  @override
  ConsumerState<FullscreenReminderScreen> createState() =>
      _FullscreenReminderScreenState();
}

class _FullscreenReminderScreenState extends ConsumerState<FullscreenReminderScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final goalAsync = ref.watch(favoriteGoalProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: goalAsync.when(
          data: (goal) => FutureBuilder(
            future: ref.read(affirmationRepositoryProvider).getRandom(),
            builder: (context, affSnapshot) {
              final affirmation = affSnapshot.data;
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.fullscreenReminder,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (goal != null) ...[
                      Text(l10n.goalCard, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      GoldCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(goal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(height: 8),
                            Text(goal.content),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (affirmation != null) ...[
                      Text(l10n.affirmation, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      GoldCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              affirmation.titleFor(locale),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            const SizedBox(height: 8),
                            Text(affirmation.contentFor(locale)),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(),
                    FilledButton(
                      onPressed: () async {
                        if (goal != null) {
                          await ref.read(goalRepositoryProvider).incrementReadCount(goal.id);
                        }
                        if (affirmation != null) {
                          await ref.read(affirmationRepositoryProvider).incrementReadCount(affirmation.id);
                        }
                        if (context.mounted) context.pop();
                      },
                      child: Text(l10n.alreadyRead),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () async {
                        await ref.read(notificationServiceProvider).snooze10Minutes();
                        if (context.mounted) context.pop();
                      },
                      child: Text(l10n.remindAgain10Min),
                    ),
                  ],
                ),
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('${l10n.error}: $e')),
        ),
      ),
    );
  }
}
