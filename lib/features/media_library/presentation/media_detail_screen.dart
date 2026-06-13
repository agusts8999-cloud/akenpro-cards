import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/models/media_library_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class MediaDetailScreen extends ConsumerWidget {
  const MediaDetailScreen({super.key, required this.mediaId});

  final int mediaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaAsync = ref.watch(mediaItemProvider(mediaId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Media')),
      body: mediaAsync.when(
        data: (item) {
          if (item == null) {
            return const Center(child: Text('Media tidak ditemukan'));
          }
          return _MediaDetailBody(item: item);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _MediaDetailBody extends ConsumerWidget {
  const _MediaDetailBody({required this.item});

  final MediaLibraryModel item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (item.thumbnail != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(item.thumbnail!, fit: BoxFit.cover),
            ),
          ),
        const SizedBox(height: 16),
        Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('${item.category} • ${item.mediaType.toUpperCase()}',
            style: const TextStyle(color: AppColors.textMuted)),
        if (item.channelName != null) ...[
          const SizedBox(height: 4),
          Text('Channel: ${item.channelName}', style: const TextStyle(color: AppColors.textMuted)),
        ],
        if (item.description != null) ...[
          const SizedBox(height: 16),
          Text(item.description!),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _play(context, ref),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Putar'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            final playlists = await ref.read(playlistsProvider.future);
            if (!context.mounted) return;
            await showModalBottomSheet<void>(
              context: context,
              builder: (ctx) => ListView(
                children: [
                  const ListTile(title: Text('Tambah ke Playlist')),
                  ...playlists.map(
                    (p) => ListTile(
                      title: Text(p.name),
                      onTap: () async {
                        await ref.read(playlistRepositoryProvider).addItem(p.id, item.id);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Ditambahkan ke ${p.name}')),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.playlist_add),
          label: const Text('Tambah ke Playlist'),
        ),
      ],
    );
  }

  void _play(BuildContext context, WidgetRef ref) {
    ref.read(mediaLibraryRepositoryProvider).logMediaSession();
    switch (item.mediaType) {
      case 'youtube':
        context.push('/media/youtube/${item.id}');
      case 'audio':
        context.push('/media/audio/${item.id}');
      case 'video':
        context.push('/media/video/${item.id}');
      case 'pdf':
        context.push('/media/pdf/${item.id}');
    }
  }
}
