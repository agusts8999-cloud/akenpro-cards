import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/goal_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goalId});

  final int? goalId;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = AppConstants.goalCategories.first;
  DateTime? _targetDate;
  bool _isFavorite = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGoal();
  }

  Future<void> _loadGoal() async {
    if (widget.goalId != null) {
      final goal = await ref.read(goalRepositoryProvider).getById(widget.goalId!);
      if (goal != null && mounted) {
        _titleController.text = goal.title;
        _contentController.text = goal.content;
        _amountController.text = goal.targetAmount > 0 ? goal.targetAmount.toString() : '';
        _category = goal.category;
        _targetDate = goal.targetDate;
        _isFavorite = goal.isFavorite;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.goalId == null) {
      final isPremium = await ref.read(premiumServiceProvider).isPremium();
      final goals = await ref.read(goalRepositoryProvider).getAll();
      if (!isPremium && goals.length >= AppConstants.freeGoalLimit) {
        if (mounted) context.push('/paywall');
        return;
      }
    }
    final repo = ref.read(goalRepositoryProvider);
    final now = DateTime.now();
    final goal = GoalModel(
      id: widget.goalId ?? 0,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      category: _category,
      targetAmount: double.tryParse(_amountController.text) ?? 0,
      targetDate: _targetDate,
      isFavorite: _isFavorite,
      createdAt: now,
      updatedAt: now,
    );

    if (widget.goalId == null) {
      await repo.insert(goal);
    } else {
      final existing = await repo.getById(widget.goalId!);
      await repo.update(goal.copyWith(
        id: widget.goalId!,
        readCount: existing?.readCount ?? 0,
        createdAt: existing?.createdAt ?? now,
      ));
    }

    ref.invalidate(goalsProvider);
    ref.invalidate(favoriteGoalProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.goalId == null ? 'Tambah Goal' : 'Edit Goal'),
        actions: [TextButton(onPressed: _save, child: const Text('Simpan'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Konten Goal'),
              maxLines: 8,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: AppConstants.goalCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Target Amount (opsional)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Target Date'),
              subtitle: Text(_targetDate == null ? 'Belum diatur' : DateFormat('dd MMM yyyy').format(_targetDate!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _targetDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (date != null) setState(() => _targetDate = date);
              },
            ),
            SwitchListTile(
              title: const Text('Favorite Goal'),
              value: _isFavorite,
              onChanged: (v) => setState(() => _isFavorite = v),
            ),
          ],
        ),
      ),
    );
  }
}
