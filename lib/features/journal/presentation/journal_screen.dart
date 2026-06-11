import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/models/journal_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _gratitudeController = TextEditingController();
  final _opportunityController = TextEditingController();
  final _lessonController = TextEditingController();
  final _focusController = TextEditingController();
  JournalModel? _todayEntry;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    final entry = await ref.read(journalRepositoryProvider).getToday();
    if (entry != null) {
      _todayEntry = entry;
      _gratitudeController.text = entry.gratitude;
      _opportunityController.text = entry.opportunity;
      _lessonController.text = entry.lesson;
      _focusController.text = entry.tomorrowFocus;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _gratitudeController.dispose();
    _opportunityController.dispose();
    _lessonController.dispose();
    _focusController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(journalRepositoryProvider);
    final entry = JournalModel(
      id: _todayEntry?.id ?? 0,
      gratitude: _gratitudeController.text.trim(),
      opportunity: _opportunityController.text.trim(),
      lesson: _lessonController.text.trim(),
      tomorrowFocus: _focusController.text.trim(),
      createdAt: _todayEntry?.createdAt ?? DateTime.now(),
    );

    if (_todayEntry == null) {
      await repo.insert(entry);
    } else {
      await repo.update(entry);
    }

    ref.invalidate(journalsProvider);
    ref.invalidate(statisticsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jurnal tersimpan! +15 poin')),
      );
    }
    await _loadToday();
  }

  @override
  Widget build(BuildContext context) {
    final journals = ref.watch(journalsProvider);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prosperity Journal'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now()),
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _JournalField(label: 'Syukur Hari Ini', controller: _gratitudeController),
          _JournalField(label: 'Peluang Hari Ini', controller: _opportunityController),
          _JournalField(label: 'Pembelajaran Hari Ini', controller: _lessonController),
          _JournalField(label: 'Fokus Besok', controller: _focusController),
          const SizedBox(height: 24),
          const Text('Riwayat Jurnal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          journals.when(
            data: (list) => Column(
              children: list.take(10).map((j) {
                return Card(
                  child: ListTile(
                    title: Text(DateFormat('dd MMM yyyy').format(j.createdAt)),
                    subtitle: Text(j.gratitude, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                );
              }).toList(),
            ),
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}

class _JournalField extends StatelessWidget {
  const _JournalField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        maxLines: 3,
      ),
    );
  }
}
