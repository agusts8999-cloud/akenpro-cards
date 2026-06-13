import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/providers/providers.dart';

class PlaylistListScreen extends ConsumerWidget {
  const PlaylistListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Playlist')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final nameController = TextEditingController();
          final created = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Playlist Baru'),
              content: TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Nama playlist'),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Buat')),
              ],
            ),
          );
          if (created == true && nameController.text.trim().isNotEmpty) {
            await ref.read(playlistRepositoryProvider).create(nameController.text.trim());
            ref.invalidate(playlistsProvider);
          }
        },
        child: const Icon(Icons.add),
      ),
      body: playlists.when(
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final playlist = list[index];
            return ListTile(
              leading: const Icon(Icons.playlist_play),
              title: Text(playlist.name),
              subtitle: Text('${playlist.itemCount} item'),
              onTap: () => context.push('/media/playlists/${playlist.id}'),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(playlistItemsProvider(playlistId));

    return Scaffold(
      appBar: AppBar(title: const Text('Playlist')),
      body: items.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Playlist kosong'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              return ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(item.title),
                subtitle: Text(item.mediaType),
                onTap: () => context.push('/media/detail/${item.id}'),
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
