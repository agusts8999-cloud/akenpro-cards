import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/media_file_service.dart';

class MediaYoutubePlayerScreen extends ConsumerWidget {
  const MediaYoutubePlayerScreen({super.key, required this.mediaId});

  final int mediaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaAsync = ref.watch(mediaItemProvider(mediaId));

    return Scaffold(
      appBar: AppBar(title: const Text('YouTube')),
      body: mediaAsync.when(
        data: (item) {
          if (item == null || item.youtubeVideoId == null) {
            return const Center(child: Text('Video tidak tersedia'));
          }
          final controller = WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..loadRequest(Uri.parse(YoutubeMetadataService.embedUrl(item.youtubeVideoId!)));
          return WebViewWidget(controller: controller);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class MediaAudioPlayerScreen extends ConsumerStatefulWidget {
  const MediaAudioPlayerScreen({super.key, required this.mediaId});

  final int mediaId;

  @override
  ConsumerState<MediaAudioPlayerScreen> createState() => _MediaAudioPlayerScreenState();
}

class _MediaAudioPlayerScreenState extends ConsumerState<MediaAudioPlayerScreen> {
  bool _loop = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final item = await ref.read(mediaLibraryRepositoryProvider).getById(widget.mediaId);
    if (item?.filePath == null) return;
    await ref.read(audioPlayerServiceProvider).playFile(
          item!.filePath!,
          title: item.title,
          loop: _loop,
        );
  }

  @override
  Widget build(BuildContext context) {
    final mediaAsync = ref.watch(mediaItemProvider(widget.mediaId));
    final player = ref.watch(audioPlayerServiceProvider).player;

    return Scaffold(
      appBar: AppBar(title: const Text('Audio Player')),
      body: mediaAsync.when(
        data: (item) {
          if (item == null) return const Center(child: Text('Audio tidak ditemukan'));
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.audiotrack, size: 96),
                const SizedBox(height: 16),
                Text(item.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                StreamBuilder(
                  stream: player.positionStream,
                  builder: (context, snapshot) {
                    final pos = snapshot.data ?? Duration.zero;
                    final dur = player.duration ?? Duration.zero;
                    return Column(
                      children: [
                        Slider(
                          value: pos.inSeconds.toDouble().clamp(0, dur.inSeconds.toDouble().clamp(1, double.infinity)),
                          max: dur.inSeconds.toDouble().clamp(1, double.infinity),
                          onChanged: (v) => player.seek(Duration(seconds: v.toInt())),
                        ),
                        Text('${_fmt(pos)} / ${_fmt(dur)}'),
                      ],
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(_loop ? Icons.repeat_one : Icons.repeat),
                      onPressed: () async {
                        setState(() => _loop = !_loop);
                        await player.setLoopMode(_loop ? LoopMode.one : LoopMode.off);
                      },
                    ),
                    StreamBuilder<bool>(
                      stream: player.playingStream,
                      builder: (context, snapshot) {
                        final playing = snapshot.data ?? false;
                        return IconButton(
                          iconSize: 56,
                          icon: Icon(playing ? Icons.pause_circle : Icons.play_circle),
                          onPressed: () => ref.read(audioPlayerServiceProvider).togglePlayPause(),
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(item.isFavorite ? Icons.favorite : Icons.favorite_border),
                      onPressed: () async {
                        await ref.read(mediaLibraryRepositoryProvider).toggleFavorite(item.id);
                        ref.invalidate(mediaItemProvider(widget.mediaId));
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
