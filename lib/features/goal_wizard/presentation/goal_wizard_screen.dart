import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/goal_model.dart';
import 'package:akenpro_cards/core/models/goal_wizard_data.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/goal_generator_service.dart';
import 'package:akenpro_cards/core/widgets/gold_card.dart';

class GoalWizardScreen extends ConsumerStatefulWidget {
  const GoalWizardScreen({super.key});

  @override
  ConsumerState<GoalWizardScreen> createState() => _GoalWizardScreenState();
}

class _GoalWizardScreenState extends ConsumerState<GoalWizardScreen> {
  final _pageController = PageController();
  final _generator = GoalGeneratorService();
  final _analyzer = SmartGoalAnalyzer();

  GoalWizardData _data = const GoalWizardData();
  int _step = 0;
  String _generated = '';
  SmartGoalAnalysis? _analysis;
  bool _advanced = false;
  bool _saving = false;

  static const _stepCount = 9;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < _stepCount - 1) {
      setState(() => _step++);
      _pageController.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      _finishWizard();
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
      _pageController.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _finishWizard() {
    final data = _data.copyWith(advancedMode: _advanced);
    final content = _generator.generate(data);
    final analysis = _analyzer.analyze(data, content);
    setState(() {
      _generated = content;
      _analysis = analysis;
      _step = _stepCount;
    });
    _pageController.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  Future<void> _saveGoal({bool goVisionBoard = false}) async {
    if (_generated.isEmpty || _saving) return;
    setState(() => _saving = true);

    try {
      final isPremium = await ref.read(premiumServiceProvider).isPremium();
      final goals = await ref.read(goalRepositoryProvider).getAll();
      if (!isPremium && goals.length >= AppConstants.freeGoalLimit) {
        if (mounted) context.push('/paywall');
        return;
      }

      final now = DateTime.now();
      final targetDate = _data.resolveTargetDate();
      final goal = GoalModel(
        id: 0,
        title: _data.desiredOutcome.trim(),
        content: _generated,
        category: _data.mapAreaToCategory(),
        targetDate: targetDate,
        isFavorite: true,
        whyImportant: _data.whyImportant,
        benefits: _data.benefits,
        beneficiaries: _data.beneficiaries,
        obstacles: _data.obstacles,
        firstAction: _data.firstAction,
        commitment: _data.commitment,
        smartScore: _analysis?.score ?? 0,
        wizardArea: _data.area,
        todayAction: _data.firstAction,
        createdAt: now,
        updatedAt: now,
      );

      await ref.read(goalRepositoryProvider).insert(goal);
      ref.invalidate(goalsProvider);
      ref.invalidate(favoriteGoalProvider);

      if (!mounted) return;
      if (goVisionBoard) {
        context.go('/vision');
      } else {
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onResult = _step >= _stepCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(onResult ? 'Goal Card Anda' : 'Goal Wizard (${_step + 1}/$_stepCount)'),
      ),
      body: Column(
        children: [
          if (!onResult)
            LinearProgressIndicator(value: (_step + 1) / _stepCount, color: AppColors.primary),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _stepArea(),
                _stepOutcome(),
                _stepWhy(),
                _stepTimeframe(),
                _stepBenefits(),
                _stepBeneficiaries(),
                _stepObstacles(),
                _stepFirstAction(),
                _stepCommitment(),
                _stepResult(),
              ],
            ),
          ),
          if (!onResult)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(onPressed: _back, child: const Text('Kembali')),
                  const Spacer(),
                  FilledButton(
                    onPressed: _canContinue() ? _next : null,
                    child: Text(_step == _stepCount - 1 ? 'Generate' : 'Lanjut'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  bool _canContinue() {
    return switch (_step) {
      0 => _data.area.isNotEmpty,
      1 => _data.desiredOutcome.trim().length >= 5,
      2 => _data.whyImportant.trim().length >= 5,
      3 => _data.timeframe.isNotEmpty,
      4 => _data.benefits.trim().length >= 3,
      5 => _data.beneficiaries.trim().length >= 3,
      6 => _data.obstacles.trim().length >= 3,
      7 => _data.firstAction.trim().length >= 3,
      8 => true,
      _ => true,
    };
  }

  Widget _stepArea() => _StepShell(
        title: 'Apa area utama yang ingin Anda tingkatkan?',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.wizardAreas.map((area) {
            return ChoiceChip(
              label: Text(area),
              selected: _data.area == area,
              onSelected: (_) => setState(() => _data = _data.copyWith(area: area)),
            );
          }).toList(),
        ),
      );

  Widget _stepOutcome() => _StepShell(
        title: 'Apa hasil yang ingin Anda capai?',
        child: TextField(
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Contoh: Pendapatan 100 juta per bulan',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _data = _data.copyWith(desiredOutcome: v)),
        ),
      );

  Widget _stepWhy() => _StepShell(
        title: 'Mengapa tujuan ini penting bagi Anda?',
        child: TextField(
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onChanged: (v) => setState(() => _data = _data.copyWith(whyImportant: v)),
        ),
      );

  Widget _stepTimeframe() => _StepShell(
        title: 'Kapan target ini ingin dicapai?',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.wizardTimeframes.map((t) {
                return ChoiceChip(
                  label: Text(t),
                  selected: _data.timeframe == t,
                  onSelected: (_) => setState(() => _data = _data.copyWith(timeframe: t)),
                );
              }).toList(),
            ),
            if (_data.timeframe == 'Custom') ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _data.customTargetDate ?? DateTime.now().add(const Duration(days: 365)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                  );
                  if (date != null) {
                    setState(() => _data = _data.copyWith(customTargetDate: date));
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _data.customTargetDate == null
                      ? 'Pilih tanggal'
                      : DateFormat('dd MMM yyyy').format(_data.customTargetDate!),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _stepBenefits() => _StepShell(
        title: 'Apa manfaat yang akan Anda rasakan jika tujuan ini tercapai?',
        child: TextField(
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onChanged: (v) => setState(() => _data = _data.copyWith(benefits: v)),
        ),
      );

  Widget _stepBeneficiaries() => _StepShell(
        title: 'Siapa yang akan ikut merasakan manfaatnya?',
        child: TextField(
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onChanged: (v) => setState(() => _data = _data.copyWith(beneficiaries: v)),
        ),
      );

  Widget _stepObstacles() => _StepShell(
        title: 'Hambatan terbesar saat ini?',
        child: TextField(
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onChanged: (v) => setState(() => _data = _data.copyWith(obstacles: v)),
        ),
      );

  Widget _stepFirstAction() => _StepShell(
        title: 'Tindakan pertama yang akan dilakukan?',
        child: TextField(
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onChanged: (v) => setState(() => _data = _data.copyWith(firstAction: v)),
        ),
      );

  Widget _stepCommitment() => _StepShell(
        title: 'Berapa komitmen Anda?',
        child: Column(
          children: [
            Text('${_data.commitment}/10', style: Theme.of(context).textTheme.headlineMedium),
            Slider(
              min: 1,
              max: 10,
              divisions: 9,
              value: _data.commitment.toDouble(),
              onChanged: (v) => setState(() => _data = _data.copyWith(commitment: v.round())),
            ),
          ],
        ),
      );

  Widget _stepResult() {
    final analysis = _analysis;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Advanced Goal Generator'),
          subtitle: const Text('Goal Card lebih detail dan personal'),
          value: _advanced,
          onChanged: (v) {
            setState(() {
              _advanced = v;
              _data = _data.copyWith(advancedMode: v);
              _generated = _generator.generate(_data);
              _analysis = _analyzer.analyze(_data, _generated);
            });
          },
        ),
        if (analysis != null) ...[
          GoldCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SMART Score: ${analysis.score}/100',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 8),
                _SmartRow('Jelas', analysis.isClear),
                _SmartRow('Terukur', analysis.isMeasurable),
                _SmartRow('Target Waktu', analysis.hasDeadline),
                _SmartRow('Realistis', analysis.isRealistic),
                _SmartRow('Inspiratif', analysis.isInspiring),
                if (analysis.feedback.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...analysis.feedback.map((f) => Text('• $f', style: const TextStyle(color: AppColors.textMuted))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        GoldCard(
          child: Text(_generated, style: const TextStyle(height: 1.6, fontSize: 16)),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : () => _saveGoal(),
          child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Simpan Goal Card'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _saving ? null : () => _saveGoal(goVisionBoard: true),
          icon: const Icon(Icons.grid_view),
          label: const Text('Simpan & Tambah ke Vision Board'),
        ),
        const SizedBox(height: 16),
        const ListTile(
          leading: Icon(Icons.psychology_outlined, color: AppColors.primary),
          title: Text('Aken AI Coach'),
          subtitle: Text('Premium — pantau progres mingguan, analisa jurnal, dan saran tindakan (segera hadir)'),
        ),
      ],
    );
  }
}

class _StepShell extends StatelessWidget {
  const _StepShell({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 24),
        child,
      ],
    );
  }
}

class _SmartRow extends StatelessWidget {
  const _SmartRow(this.label, this.ok);

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18, color: ok ? Colors.green : AppColors.textMuted),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
