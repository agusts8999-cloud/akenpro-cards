import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/vision_board_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class VisionBoardScreen extends ConsumerStatefulWidget {
  const VisionBoardScreen({super.key});

  @override
  ConsumerState<VisionBoardScreen> createState() => _VisionBoardScreenState();
}

class _VisionBoardScreenState extends ConsumerState<VisionBoardScreen> {
  final _picker = ImagePicker();

  Future<void> _addImage() async {
    final isPremium = await ref.read(premiumServiceProvider).isPremium();
    final repo = ref.read(visionBoardRepositoryProvider);
    final existing = await repo.getAll();
    if (!isPremium && existing.length >= AppConstants.freeVisionLimit) {
      if (mounted) context.push('/paywall');
      return;
    }
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final path = await repo.copyImageToAppDir(picked.path);
    final items = await repo.getAll();
    await repo.insert(VisionBoardModel(
      id: 0,
      imagePath: path,
      sortOrder: items.length,
      createdAt: DateTime.now(),
    ));
    ref.invalidate(visionBoardProvider);
  }

  void _openFullscreen(List<VisionBoardModel> items, int index) {
  Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _VisionFullscreen(items: items, initialIndex: index),
      ),
    );
  }

  void _startSlideshow(List<VisionBoardModel> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _VisionSlideshow(items: items),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visionBoard = ref.watch(visionBoardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vision Board'),
        actions: [
          IconButton(
            icon: const Icon(Icons.slideshow),
            onPressed: () {
              visionBoard.whenData((items) {
                if (items.isNotEmpty) _startSlideshow(items);
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addImage,
        child: const Icon(Icons.add_photo_alternate),
      ),
      body: visionBoard.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Upload gambar visi Anda'));
          }
          return ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            onReorder: (oldIndex, newIndex) async {
              if (newIndex > oldIndex) newIndex--;
              final updated = List<VisionBoardModel>.from(items);
              final item = updated.removeAt(oldIndex);
              updated.insert(newIndex, item);
              await ref.read(visionBoardRepositoryProvider).updateOrder(updated);
              ref.invalidate(visionBoardProvider);
            },
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                key: ValueKey(item.id),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _openFullscreen(items, index),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.file(File(item.imagePath), fit: BoxFit.cover),
                      ),
                    ),
                    ListTile(
                      title: Text(item.description ?? 'Visi ${index + 1}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: () async {
                          await ref.read(visionBoardRepositoryProvider).delete(item.id);
                          ref.invalidate(visionBoardProvider);
                        },
                      ),
                      leading: const Icon(Icons.drag_handle),
                    ),
                  ],
                ),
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

class _VisionFullscreen extends StatelessWidget {
  const _VisionFullscreen({required this.items, required this.initialIndex});

  final List<VisionBoardModel> items;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.file(File(items[index].imagePath), fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}

class _VisionSlideshow extends StatefulWidget {
  const _VisionSlideshow({required this.items});

  final List<VisionBoardModel> items;

  @override
  State<_VisionSlideshow> createState() => _VisionSlideshowState();
}

class _VisionSlideshowState extends State<_VisionSlideshow> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        setState(() => _index = (_index + 1) % widget.items.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Image.file(
              File(widget.items[_index].imagePath),
              key: ValueKey(_index),
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 48,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
