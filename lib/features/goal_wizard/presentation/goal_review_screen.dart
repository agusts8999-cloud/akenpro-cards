import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/models/goal_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/widgets/gold_card.dart';

class GoalReviewScreen extends ConsumerStatefulWidget {
  const GoalReviewScreen({super.key});

  @override
  ConsumerState<GoalReviewScreen> createState() => _GoalReviewScreenState();
}

class _GoalReviewScreenState extends ConsumerState<GoalReviewScreen> {
  final _actionController = TextEditingController();
  int? _loadedGoalId;

  @override
  void dispose() {
    _actionController.dispose();
    super.dispose();
  }

  void _syncGoal(GoalModel? goal) {
    if (goal == null || _loadedGoalId == goal.id) return;
    _loadedGoalId = goal.id;
    _actionController.text = goal.todayAction ?? goal.firstAction ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final favoriteGoal = ref.watch(favoriteGoalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Goal Review')),
      body: favoriteGoal.when(
        data: (goal) {
          if (goal == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Belum ada Goal Utama'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/goals/wizard'),
                    child: const Text('Buat dengan Goal Wizard'),
                  ),
                ],
              ),
            );
          }
          _syncGoal(goal);
          return _ReviewBody(goal: goal, actionController: _actionController);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _ReviewBody extends ConsumerWidget {
  const _ReviewBody({required this.goal, required this.actionController});

  final GoalModel goal;
  final TextEditingController actionController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = goal.smartScore.clamp(0, 100);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GoldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tujuan Utama Anda', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(goal.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InfoCard('Alasan Anda Memulainya', goal.whyImportant ?? '-'),
        _InfoCard(
          'Target Tanggal',
          goal.targetDate != null ? DateFormat('dd MMMM yyyy').format(goal.targetDate!) : '-',
        ),
        _InfoCard('Progress Saat Ini', 'SMART Score $progress/100 • ${goal.readCount} kali dibaca'),
        const SizedBox(height: 12),
        TextField(
          controller: actionController,
          decoration: const InputDecoration(
            labelText: 'Tindakan Hari Ini',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () async {
            await ref.read(goalRepositoryProvider).updateTodayAction(
                  goal.id,
                  actionController.text.trim(),
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tindakan hari ini disimpan')),
              );
            }
          },
          child: const Text('Simpan Tindakan Hari Ini'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.push('/goals/read/${goal.id}'),
          child: const Text('Baca Goal Card'),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        subtitle: Text(value),
      ),
    );
  }
}
