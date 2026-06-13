import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/providers/startup_provider.dart';
import 'package:akenpro_cards/core/services/startup_service.dart';
import 'package:akenpro_cards/core/widgets/app_logo.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  String _labelForStep(AppLocalizations l10n, StartupStepId id) {
    switch (id) {
      case StartupStepId.preparing:
        return l10n.startupPreparing;
      case StartupStepId.database:
        return l10n.startupDatabase;
      case StartupStepId.preferences:
        return l10n.startupPreferences;
      case StartupStepId.security:
        return l10n.startupSecurity;
      case StartupStepId.ready:
        return l10n.startupReady;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startup = ref.watch(startupProvider);
    final l10n = AppLocalizations.of(context)!;
    final active = startup.activeStep;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const AppLogo(size: 140, showTagline: true),
              const SizedBox(height: 32),
              if (active != null)
                Text(
                  _labelForStep(l10n, active.id),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: startup.progress > 0 ? startup.progress : null,
                  minHeight: 6,
                  backgroundColor: AppColors.divider,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: startup.steps.map((step) {
                    return _StepTile(
                      label: _labelForStep(l10n, step.id),
                      status: step.status,
                      errorMessage: step.errorMessage,
                    );
                  }).toList(),
                ),
              ),
              if (startup.fatalError != null) ...[
                Text(
                  l10n.startupFailed,
                  style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  startup.fatalError!,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  textAlign: TextAlign.center,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: startup.isRunning
                      ? null
                      : () => ref.read(startupProvider.notifier).retry(),
                  child: Text(l10n.startupRetry),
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

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.label,
    required this.status,
    this.errorMessage,
  });

  final String label;
  final StartupStepStatus status;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    Widget leading;
    switch (status) {
      case StartupStepStatus.pending:
        leading = const Icon(Icons.circle_outlined, size: 18, color: AppColors.textMuted);
      case StartupStepStatus.active:
        leading = const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
        );
      case StartupStepStatus.done:
        leading = const Icon(Icons.check_circle, size: 18, color: AppColors.primary);
      case StartupStepStatus.error:
        leading = const Icon(Icons.error_outline, size: 18, color: AppColors.error);
    }

    return ListTile(
      dense: true,
      leading: leading,
      title: Text(
        label,
        style: TextStyle(
          color: status == StartupStepStatus.pending ? AppColors.textMuted : AppColors.text,
          fontWeight: status == StartupStepStatus.active ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: errorMessage != null
          ? Text(errorMessage!, style: const TextStyle(color: AppColors.error, fontSize: 11))
          : null,
    );
  }
}
