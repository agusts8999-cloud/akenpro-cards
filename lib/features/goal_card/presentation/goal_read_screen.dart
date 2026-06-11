import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class GoalReadScreen extends ConsumerStatefulWidget {
  const GoalReadScreen({super.key, required this.goalId});

  final int goalId;

  @override
  ConsumerState<GoalReadScreen> createState() => _GoalReadScreenState();
}

class _GoalReadScreenState extends ConsumerState<GoalReadScreen> {
  final _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  bool _autoScroll = false;
  double _scrollSpeed = 1.0;

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleAutoScroll() {
    setState(() => _autoScroll = !_autoScroll);
    _autoScrollTimer?.cancel();
    if (_autoScroll) {
      _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(
            (_scrollController.offset + _scrollSpeed).clamp(
              0,
              _scrollController.position.maxScrollExtent,
            ),
          );
        }
      });
    }
  }

  Future<void> _markAsRead() async {
    await ref.read(goalRepositoryProvider).incrementReadCount(widget.goalId);
    ref.invalidate(goalsProvider);
    ref.invalidate(statisticsProvider);
    ref.invalidate(favoriteGoalProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal dibaca! +10 poin')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: ref.read(goalRepositoryProvider).getById(widget.goalId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final goal = snapshot.data!;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(goal.title),
            actions: [
              IconButton(
                icon: Icon(_autoScroll ? Icons.pause : Icons.play_arrow),
                onPressed: _toggleAutoScroll,
              ),
              IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () => ref.read(ttsServiceProvider).speakGoal(goal.content),
              ),
              IconButton(
                icon: const Icon(Icons.check),
                onPressed: _markAsRead,
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (_autoScroll)
                    Slider(
                      value: _scrollSpeed,
                      min: 0.5,
                      max: 5,
                      onChanged: (v) => setState(() => _scrollSpeed = v),
                      activeColor: AppColors.primary,
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Text(
                        goal.content,
                        style: const TextStyle(fontSize: 22, height: 1.8, color: AppColors.text),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_fullscreen),
                    label: const Text('Selesai Membaca'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
