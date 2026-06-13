import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/media_library_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/media_file_service.dart';

class MediaAddScreen extends ConsumerStatefulWidget {
  const MediaAddScreen({super.key});

  @override
  ConsumerState<MediaAddScreen> createState() => _MediaAddScreenState();
}

class _MediaAddScreenState extends ConsumerState<MediaAddScreen> {
  final _youtubeController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _mediaType = 'youtube';
  String _category = AppConstants.mediaCategories.first;
  bool _loading = false;
  String? _pickedPath;

  @override
  void dispose() {
    _youtubeController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    FilePickerResult? result;
    if (_mediaType == 'audio') {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.audioExtensions.map((e) => e.substring(1)).toList(),
      );
    } else if (_mediaType == 'video') {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.videoExtensions.map((e) => e.substring(1)).toList(),
      );
    } else if (_mediaType == 'pdf') {
      result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    }
    if (result == null || result.files.single.path == null) return;
    setState(() {
      _pickedPath = result!.files.single.path;
      if (_titleController.text.isEmpty) {
        _titleController.text = result.files.single.name;
      }
    });
  }

  Future<void> _fetchYoutube() async {
    final url = _youtubeController.text.trim();
    if (url.isEmpty) return;
    setState(() => _loading = true);
    try {
      final meta = await ref.read(youtubeMetadataServiceProvider).fetchMetadata(url);
      _titleController.text = meta.title;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ditemukan: ${meta.title}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final repo = ref.read(mediaLibraryRepositoryProvider);
    final isPremium = await ref.read(premiumServiceProvider).isPremium();
    final count = await repo.countAll();
    if (!isPremium && count >= AppConstants.freeMediaLimit) {
      if (mounted) context.push('/paywall');
      return;
    }

    setState(() => _loading = true);
    try {
      final now = DateTime.now();
      String? filePath;
      String? youtubeUrl;
      String? videoId;
      String? channel;
      String? thumbnail;
      var title = _titleController.text.trim();

      if (_mediaType == 'youtube') {
        final url = _youtubeController.text.trim();
        videoId = YoutubeMetadataService.extractVideoId(url);
        if (videoId == null) throw FormatException('URL YouTube tidak valid');
        final meta = await ref.read(youtubeMetadataServiceProvider).fetchMetadata(url);
        youtubeUrl = YoutubeMetadataService.normalizeUrl(url, videoId);
        title = title.isEmpty ? meta.title : title;
        channel = meta.channelName;
        thumbnail = meta.thumbnailUrl;
      } else {
        if (_pickedPath == null) throw StateError('Pilih file terlebih dahulu');
        filePath = await repo.importFile(_pickedPath!, _mediaType);
        if (title.isEmpty) title = _pickedPath!.split(RegExp(r'[/\\]')).last;
      }

      await repo.insert(MediaLibraryModel(
        id: 0,
        title: title,
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        category: _category,
        mediaType: _mediaType,
        filePath: filePath,
        youtubeUrl: youtubeUrl,
        youtubeVideoId: videoId,
        channelName: channel,
        thumbnail: thumbnail,
        createdAt: now,
      ));

      ref.invalidate(mediaLibraryProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Media'),
        actions: [
          TextButton(onPressed: _loading ? null : _save, child: const Text('Simpan')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _mediaType,
            decoration: const InputDecoration(labelText: 'Tipe Media'),
            items: const [
              DropdownMenuItem(value: 'youtube', child: Text('YouTube Link')),
              DropdownMenuItem(value: 'audio', child: Text('Audio File')),
              DropdownMenuItem(value: 'video', child: Text('Video File')),
              DropdownMenuItem(value: 'pdf', child: Text('PDF')),
            ],
            onChanged: (v) => setState(() {
              _mediaType = v!;
              _pickedPath = null;
            }),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: AppConstants.mediaCategories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
          ),
          const SizedBox(height: 16),
          if (_mediaType == 'youtube') ...[
            TextField(
              controller: _youtubeController,
              decoration: InputDecoration(
                labelText: 'URL YouTube',
                hintText: 'https://youtube.com/...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.cloud_download_outlined),
                  onPressed: _loading ? null : _fetchYoutube,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            OutlinedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.upload_file),
              label: Text(_pickedPath == null ? 'Pilih File' : 'File: ${_pickedPath!.split(RegExp(r'[/\\]')).last}'),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Judul'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Deskripsi (opsional)'),
            maxLines: 3,
          ),
          if (_loading) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
