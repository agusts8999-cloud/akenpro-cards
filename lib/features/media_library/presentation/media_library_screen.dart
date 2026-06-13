import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/media_library_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class MediaLibraryScreen extends ConsumerStatefulWidget {
  const MediaLibraryScreen({super.key});

  @override
  ConsumerState<MediaLibraryScreen> createState() => _MediaLibraryScreenState();
}

class _MediaLibraryScreenState extends ConsumerState<MediaLibraryScreen> {
  String _category = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final media = ref.watch(mediaLibraryProvider((
      category: _category == 'All' ? null : _category,
      mediaType: null,
      query: _query.isEmpty ? null : _query,
    )));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multimedia Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_play),
            onPressed: () => context.push('/media/playlists'),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/media/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari video, audio, PDF...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _CategoryChip(
                  label: 'Semua',
                  selected: _category == 'All',
                  onTap: () => setState(() => _category = 'All'),
                ),
                ...AppConstants.mediaCategories.map(
                  (c) => _CategoryChip(
                    label: c,
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: media.when(
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.video_library_outlined, size: 64, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        const Text('Belum ada media'),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => context.push('/media/add'),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Media'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _MediaTile(
                    item: items[index],
                    onTap: () => context.push('/media/detail/${items[index].id}'),
                    onFavorite: () async {
                      await ref.read(mediaLibraryRepositoryProvider).toggleFavorite(items[index].id);
                      ref.invalidate(mediaLibraryProvider);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.item, required this.onTap, required this.onFavorite});

  final MediaLibraryModel item;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  IconData _iconForType() {
    return switch (item.mediaType) {
      'youtube' => Icons.play_circle_outline,
      'audio' => Icons.audiotrack,
      'video' => Icons.movie_outlined,
      'pdf' => Icons.picture_as_pdf,
      _ => Icons.insert_drive_file,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 72,
              child: item.thumbnail != null && item.thumbnail!.isNotEmpty
                  ? Image.network(item.thumbnail!, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder())
                  : _placeholder(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${item.category} • ${item.mediaType.toUpperCase()}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    if (item.channelName != null)
                      Text(item.channelName!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: Icon(item.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: item.isFavorite ? AppColors.primary : null),
              onPressed: onFavorite,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.card,
      child: Icon(_iconForType(), color: AppColors.primary, size: 32),
    );
  }
}
