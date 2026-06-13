import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class GoalCardScreen extends ConsumerWidget {
  const GoalCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Goal Card')),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'wizard',
            onPressed: () => context.push('/goals/wizard'),
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Wizard'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'add',
            onPressed: () => context.push('/goals/form'),
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: goals.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Belum ada goal. Tambahkan sekarang.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final goal = list[index];
              return Card(
                child: ListTile(
                  title: Text(goal.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${goal.category} • ${goal.readCount} reads'),
                  leading: Icon(
                    goal.isFavorite ? Icons.star : Icons.flag_outlined,
                    color: goal.isFavorite ? AppColors.primary : null,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      final repo = ref.read(goalRepositoryProvider);
                      switch (value) {
                        case 'read':
                          context.push('/goals/read/${goal.id}');
                        case 'edit':
                          context.push('/goals/form', extra: goal.id);
                        case 'favorite':
                          await repo.toggleFavorite(goal.id);
                          ref.invalidate(goalsProvider);
                          ref.invalidate(favoriteGoalProvider);
                        case 'delete':
                          await repo.delete(goal.id);
                          ref.invalidate(goalsProvider);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'read', child: Text('Baca')),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'favorite', child: Text('Favorite')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                  onTap: () => context.push('/goals/read/${goal.id}'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
