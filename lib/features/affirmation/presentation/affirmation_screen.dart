import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/tts_service.dart';
import 'package:akenpro_cards/features/affirmation/presentation/widgets/affirmation_voice_bar.dart';

class AffirmationScreen extends ConsumerStatefulWidget {
  const AffirmationScreen({super.key});

  @override
  ConsumerState<AffirmationScreen> createState() => _AffirmationScreenState();
}

class _AffirmationScreenState extends ConsumerState<AffirmationScreen> {
  String _category = 'All';
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _playAffirmation(AffirmationModel item) async {
    await ref.read(ttsServiceProvider).speakAffirmation(
          text: item.content,
          title: item.title,
          affirmationId: item.id,
        );
    await ref.read(affirmationRepositoryProvider).incrementReadCount(item.id);
    ref.invalidate(statisticsProvider);
  }

  Future<void> _showForm({AffirmationModel? item}) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final contentController = TextEditingController(text: item?.content ?? '');
    var category = item?.category ?? AppConstants.affirmationCategories.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Tambah Afirmasi' : 'Edit Afirmasi'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul')),
              TextField(controller: contentController, decoration: const InputDecoration(labelText: 'Konten'), maxLines: 4),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: AppConstants.affirmationCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => category = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (saved != true) return;
    final repo = ref.read(affirmationRepositoryProvider);
    final now = DateTime.now();
    if (item == null) {
      await repo.insert(AffirmationModel(
        id: 0,
        title: titleController.text.trim(),
        content: contentController.text.trim(),
        category: category,
        createdAt: now,
        updatedAt: now,
      ));
    } else {
      await repo.update(item.copyWith(
        title: titleController.text.trim(),
        content: contentController.text.trim(),
        category: category,
        updatedAt: now,
      ));
    }
    ref.invalidate(affirmationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final affirmations = ref.watch(affirmationsProvider((
      category: _category == 'All' ? null : _category,
      query: _query.isEmpty ? null : _query,
    )));
    final playback = ref.watch(ttsPlaybackProvider).valueOrNull ?? const TtsPlaybackInfo();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Affirmation Cards'),
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over),
            tooltip: 'Suara Master',
            onPressed: () => context.push('/affirmations/voice'),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: () async {
              final random = await ref.read(affirmationRepositoryProvider).getRandom();
              if (random != null && mounted) {
                await _playAffirmation(random);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen),
            onPressed: () => context.push('/affirmations/fullscreen', extra: 0),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari afirmasi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                'All',
                ...AppConstants.affirmationCategories,
              ].map((c) {
                final selected = _category == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = c),
                    selectedColor: AppColors.primary.withValues(alpha: 0.3),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: affirmations.when(
              data: (list) => ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = list[index];
                  final isPlaying = playback.affirmationId == item.id && playback.isPlaying;
                  return Card(
                    color: isPlaying ? AppColors.primary.withValues(alpha: 0.1) : null,
                    child: ListTile(
                      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                      leading: IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: AppColors.primary,
                          size: 32,
                        ),
                        onPressed: () async {
                          if (isPlaying) {
                            await ref.read(ttsServiceProvider).stop();
                          } else {
                            await _playAffirmation(item);
                          }
                        },
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          final repo = ref.read(affirmationRepositoryProvider);
                          switch (value) {
                            case 'read':
                              await _playAffirmation(item);
                            case 'favorite':
                              await repo.toggleFavorite(item.id);
                              ref.invalidate(affirmationsProvider);
                            case 'edit':
                              await _showForm(item: item);
                            case 'delete':
                              if (!item.isDefault) {
                                await repo.delete(item.id);
                                ref.invalidate(affirmationsProvider);
                              }
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'read', child: Text('Putar Suara Master')),
                          const PopupMenuItem(value: 'favorite', child: Text('Favorite')),
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          if (!item.isDefault)
                            const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                        ],
                      ),
                      onTap: () => context.push('/affirmations/fullscreen', extra: index),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
          const AffirmationVoiceBar(),
        ],
      ),
    );
  }
}
