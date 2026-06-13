import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/widgets/gold_card.dart';
import 'package:akenpro_cards/core/widgets/stat_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    return 'Selamat Malam';
  }

  bool _isMorning() {
    final hour = DateTime.now().hour;
    return hour >= 5 && hour < 12;
  }

  bool _isNightReprogramming() {
    final hour = DateTime.now().hour;
    return hour >= 21 && hour < 23;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteGoal = ref.watch(favoriteGoalProvider);
    final stats = ref.watch(statisticsProvider);
    final affirmations = ref.watch(affirmationsProvider((category: null, query: null)));
    final scoreService = ref.watch(scoreServiceProvider);
    final dailyMedia = ref.watch(dailyMediaPickProvider);
    final nightMedia = ref.watch(nightMediaRecommendationsProvider);

    final dailyQuote = affirmations.maybeWhen(
      data: (list) {
        if (list.isEmpty) return 'Wujudkan tujuan Anda hari ini.';
        final index = DateTime.now().day % list.length;
        return list[index].content;
      },
      orElse: () => 'Wujudkan tujuan Anda hari ini.',
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(AppConstants.logoAsset, width: 32, height: 32, fit: BoxFit.cover),
            ),
            const SizedBox(width: 10),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.bar_chart), onPressed: () => context.push('/statistics')),
          IconButton(icon: const Icon(Icons.settings), onPressed: () => context.push('/settings')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(favoriteGoalProvider);
          ref.invalidate(statisticsProvider);
          ref.invalidate(affirmationsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _greeting(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              AppConstants.tagline,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            GoldCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.format_quote, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text('Daily Quote', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(dailyQuote, style: const TextStyle(fontSize: 16, height: 1.5)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_isMorning())
              GoldCard(
                onTap: () => context.push('/goals/review'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.wb_sunny_outlined, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text('Daily Goal Review', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    favoriteGoal.maybeWhen(
                      data: (goal) => Text(
                        goal == null
                            ? 'Mulai hari dengan Goal Wizard'
                            : 'Tujuan: ${goal.title}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      orElse: () => const Text('Memuat goal...'),
                    ),
                  ],
                ),
              ),
            if (_isMorning()) const SizedBox(height: 16),
            dailyMedia.when(
              data: (pick) {
                if (pick == null) return const SizedBox.shrink();
                return Column(
                  children: [
                    GoldCard(
                      onTap: () => context.push('/media/detail/${pick.id}'),
                      child: Row(
                        children: [
                          const Icon(Icons.play_circle_outline, color: AppColors.primary, size: 36),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Pengembangan Diri Hari Ini',
                                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text('Luangkan 10 menit. Video pilihan: ${pick.title}',
                                    maxLines: 2, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            if (_isNightReprogramming())
              nightMedia.when(
                data: (items) {
                  if (items.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: [
                      GoldCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.nightlight_round, color: AppColors.primary),
                                SizedBox(width: 8),
                                Text('Night Reprogramming', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text('Rekomendasi 21:00–23:00: audio afirmasi, visualisasi, motivasi.'),
                            const SizedBox(height: 8),
                            ...items.take(3).map(
                              (m) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.headphones, size: 20),
                                title: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                onTap: () => context.push('/media/detail/${m.id}'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            stats.when(
              data: (data) {
                final score = data['prosperity_score'] ?? 0;
                final streak = (data['current_streak'] ?? 0).toInt();
                final totalReads = ((data['total_goal_reads'] ?? 0) + (data['total_affirmation_reads'] ?? 0)).toInt();
                final level = scoreService.getLevelName(score);

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatTile(label: 'Streak', value: '$streak hari', icon: Icons.local_fire_department)),
                        const SizedBox(width: 12),
                        Expanded(child: StatTile(label: 'Total Reading', value: '$totalReads', icon: Icons.menu_book)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: StatTile(label: 'Prosperity Score', value: score.toInt().toString(), icon: Icons.star)),
                        const SizedBox(width: 12),
                        Expanded(child: StatTile(label: 'Level', value: level, icon: Icons.military_tech)),
                      ],
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 16),
            favoriteGoal.when(
              data: (goal) {
                if (goal == null) {
                  return GoldCard(
                    onTap: () => context.go('/goals'),
                    child: const Text('Tambahkan Goal Utama Anda'),
                  );
                }
                return GoldCard(
                  onTap: () => context.push('/goals/read/${goal.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Goal Utama', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(goal.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        goal.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      if (goal.targetDate != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Target: ${DateFormat('dd MMM yyyy').format(goal.targetDate!)}',
                          style: const TextStyle(color: AppColors.accent, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),
            const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _QuickAction(icon: Icons.flag, label: 'Read Goal', onTap: () => context.go('/goals')),
                _QuickAction(icon: Icons.auto_fix_high, label: 'Goal Wizard', onTap: () => context.push('/goals/wizard')),
                _QuickAction(icon: Icons.video_library, label: 'Media', onTap: () => context.push('/media')),
                _QuickAction(icon: Icons.auto_awesome, label: 'Affirmation', onTap: () => context.go('/affirmations')),
                _QuickAction(icon: Icons.mic, label: 'Audio', onTap: () => context.push('/audio')),
                _QuickAction(icon: Icons.edit_note, label: 'Journal', onTap: () => context.go('/journal')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
