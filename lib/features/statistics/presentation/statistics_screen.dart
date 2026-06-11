import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String _period = 'weekly';

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statisticsProvider);
    final chartData = ref.watch(chartDataProvider(_period));
    final scoreService = ref.watch(scoreServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: stats.when(
        data: (data) {
          final score = data['prosperity_score'] ?? 0;
          final level = scoreService.getLevelName(score);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(level, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      Text('Success Score: ${score.toInt()}', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _StatCard('Goal Reads', '${(data['total_goal_reads'] ?? 0).toInt()}'),
                  _StatCard('Affirmation Reads', '${(data['total_affirmation_reads'] ?? 0).toInt()}'),
                  _StatCard('Journal Entries', '${(data['total_journal_entries'] ?? 0).toInt()}'),
                  _StatCard('Listening (sec)', '${(data['listening_duration'] ?? 0).toInt()}'),
                  _StatCard('Current Streak', '${(data['current_streak'] ?? 0).toInt()} hari'),
                  _StatCard('Best Streak', '${(data['best_streak'] ?? 0).toInt()} hari'),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _PeriodChip('Daily', 'daily', _period, (v) => setState(() => _period = v)),
                  _PeriodChip('Weekly', 'weekly', _period, (v) => setState(() => _period = v)),
                  _PeriodChip('Monthly', 'monthly', _period, (v) => setState(() => _period = v)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: chartData.when(
                  data: (points) {
                    if (points.isEmpty) {
                      return const Center(child: Text('Belum ada data aktivitas'));
                    }
                    return BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                                final label = points[i]['label'] as String;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(label.substring(5), style: const TextStyle(fontSize: 10)),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        barGroups: [
                          for (var i = 0; i < points.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: (points[i]['value'] as int).toDouble(),
                                  color: AppColors.primary,
                                  width: 16,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                ),
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Error: $e'),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip(this.label, this.value, this.selected, this.onChanged);

  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected == value,
        onSelected: (_) => onChanged(value),
        selectedColor: AppColors.primary.withValues(alpha: 0.3),
      ),
    );
  }
}
