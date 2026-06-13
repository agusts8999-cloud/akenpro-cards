import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/constants/category_metadata.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/tts_service.dart';
import 'package:akenpro_cards/features/affirmation/presentation/widgets/affirmation_voice_bar.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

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
    final locale = ref.read(localeProvider);
    await ref.read(ttsServiceProvider).speakAffirmation(
          text: item.contentFor(locale),
          title: item.titleFor(locale),
          affirmationId: item.id,
        );
    await ref.read(affirmationRepositoryProvider).incrementReadCount(item.id);
    ref.invalidate(statisticsProvider);
  }

  Future<void> _showForm({AffirmationModel? item}) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.read(localeProvider);
    final titleController = TextEditingController(
      text: item?.titleFor(locale) ?? '',
    );
    final contentController = TextEditingController(
      text: item?.contentFor(locale) ?? '',
    );
    var category = item?.category ?? AppConstants.affirmationCategoryIds.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? l10n.addAffirmation : l10n.editAffirmation),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: InputDecoration(labelText: l10n.title)),
              TextField(controller: contentController, decoration: InputDecoration(labelText: l10n.content), maxLines: 4),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: AppConstants.affirmationCategoryIds.map((c) {
                  final meta = CategoryMetadata.forId(c);
                  final label = meta?.displayName(l10n) ?? c;
                  return DropdownMenuItem(value: c, child: Text(label));
                }).toList(),
                onChanged: (v) => category = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.save)),
        ],
      ),
    );

    if (saved != true) return;
    final repo = ref.read(affirmationRepositoryProvider);
    final now = DateTime.now();
    final text = titleController.text.trim();
    final content = contentController.text.trim();
    if (item == null) {
      await repo.insert(AffirmationModel(
        id: 0,
        titleId: text,
        titleEn: text,
        contentId: content,
        contentEn: content,
        category: category,
        createdAt: now,
        updatedAt: now,
      ));
    } else {
      await repo.update(item.copyWith(
        titleId: text,
        titleEn: text,
        contentId: content,
        contentEn: content,
        category: category,
        updatedAt: now,
      ));
    }
    ref.invalidate(affirmationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final affirmations = ref.watch(affirmationsProvider((
      category: _category == 'All' ? null : _category,
      query: _query.isEmpty ? null : _query,
    )));
    final playback = ref.watch(ttsPlaybackProvider).valueOrNull ?? const TtsPlaybackInfo();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.affirmationCards),
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over),
            tooltip: l10n.masterVoice,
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
                hintText: l10n.searchAffirmation,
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
                ...AppConstants.affirmationCategoryIds,
              ].map((c) {
                final selected = _category == c;
                final label = c == 'All'
                    ? l10n.all
                    : CategoryMetadata.forId(c)?.displayName(l10n) ?? c;
                final meta = c == 'All' ? null : CategoryMetadata.forId(c);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: meta != null ? Icon(meta.icon, size: 18, color: meta.color) : null,
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = c),
                    selectedColor: (meta?.color ?? AppColors.primary).withValues(alpha: 0.3),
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
                  final meta = CategoryMetadata.forId(item.category);
                  return Card(
                    color: isPlaying ? AppColors.primary.withValues(alpha: 0.1) : null,
                    child: ListTile(
                      title: Text(item.titleFor(locale), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.contentFor(locale), maxLines: 2, overflow: TextOverflow.ellipsis),
                      leading: IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: meta?.color ?? AppColors.primary,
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
                          PopupMenuItem(value: 'read', child: Text(l10n.playMasterVoice)),
                          PopupMenuItem(value: 'favorite', child: Text(l10n.favorite)),
                          PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                          if (!item.isDefault)
                            PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                        ],
                      ),
                      onTap: () => context.push('/affirmations/fullscreen', extra: index),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('${l10n.error}: $e')),
            ),
          ),
          const AffirmationVoiceBar(),
        ],
      ),
    );
  }
}
