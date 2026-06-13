import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfx/pdfx.dart';
import 'package:video_player/video_player.dart';

import 'package:akenpro_cards/core/providers/providers.dart';

class MediaVideoPlayerScreen extends ConsumerStatefulWidget {
  const MediaVideoPlayerScreen({super.key, required this.mediaId});

  final int mediaId;

  @override
  ConsumerState<MediaVideoPlayerScreen> createState() => _MediaVideoPlayerScreenState();
}

class _MediaVideoPlayerScreenState extends ConsumerState<MediaVideoPlayerScreen> {
  VideoPlayerController? _controller;
  double _speed = 1.0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final item = await ref.read(mediaLibraryRepositoryProvider).getById(widget.mediaId);
    if (item?.filePath == null) return;
    final controller = VideoPlayerController.file(File(item!.filePath!));
    await controller.initialize();
    if (item.playbackPosition > 0) {
      await controller.seekTo(Duration(seconds: item.playbackPosition));
    }
    await controller.play();
    if (mounted) setState(() => _controller = controller);
  }

  @override
  void dispose() {
    final pos = _controller?.value.position.inSeconds ?? 0;
    ref.read(mediaLibraryRepositoryProvider).updatePlaybackPosition(widget.mediaId, pos);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Video'),
        actions: [
          PopupMenuButton<double>(
            initialValue: _speed,
            onSelected: (v) async {
              setState(() => _speed = v);
              await controller.setPlaybackSpeed(v);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0.5, child: Text('0.5x')),
              PopupMenuItem(value: 1.0, child: Text('1.0x')),
              PopupMenuItem(value: 1.25, child: Text('1.25x')),
              PopupMenuItem(value: 1.5, child: Text('1.5x')),
              PopupMenuItem(value: 2.0, child: Text('2.0x')),
            ],
            icon: const Icon(Icons.speed),
          ),
        ],
      ),
      body: Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          controller.value.isPlaying ? controller.pause() : controller.play();
          setState(() {});
        },
        child: Icon(controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
      ),
    );
  }
}

class MediaPdfViewerScreen extends ConsumerStatefulWidget {
  const MediaPdfViewerScreen({super.key, required this.mediaId});

  final int mediaId;

  @override
  ConsumerState<MediaPdfViewerScreen> createState() => _MediaPdfViewerScreenState();
}

class _MediaPdfViewerScreenState extends ConsumerState<MediaPdfViewerScreen> {
  PdfController? _pdfController;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final item = await ref.read(mediaLibraryRepositoryProvider).getById(widget.mediaId);
    if (item?.filePath == null) return;
    final controller = PdfController(document: PdfDocument.openFile(item!.filePath!));
    if (mounted) setState(() => _pdfController = controller);
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pdf = _pdfController;
    if (pdf == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('PDF')),
      body: PdfView(
        controller: pdf,
        scrollDirection: Axis.vertical,
      ),
    );
  }
}
