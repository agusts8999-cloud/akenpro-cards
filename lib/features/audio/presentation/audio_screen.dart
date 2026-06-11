import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/models/audio_file_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';

class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key});

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> {
  final _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _loop = false;
  int _sleepMinutes = 0;
  String? _playingPath;

  @override
  void initState() {
    super.initState();
    ref.read(audioPlayerServiceProvider).initialize();
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final dir = await ref.read(audioRepositoryProvider).getAudioDir();
    final path = p.join(dir, 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(const RecordConfig(), path: path);
    setState(() => _isRecording = true);
  }

  Future<void> _stopRecording() async {
    final path = await _recorder.stop();
    setState(() => _isRecording = false);
    if (path == null) return;

    final titleController = TextEditingController(text: 'Rekaman ${DateTime.now().day}/${DateTime.now().month}');
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simpan Rekaman'),
        content: TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, titleController.text), child: const Text('Simpan')),
        ],
      ),
    );
    if (title == null || title.isEmpty) return;

    await ref.read(audioRepositoryProvider).insert(AudioFileModel(
      id: 0,
      title: title,
      filePath: path,
      createdAt: DateTime.now(),
    ));
    ref.invalidate(audioFilesProvider);
  }

  Future<void> _importMp3() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result == null || result.files.single.path == null) return;

    final source = result.files.single.path!;
    final dir = await ref.read(audioRepositoryProvider).getAudioDir();
    final dest = p.join(dir, p.basename(source));
    await File(source).copy(dest);

    await ref.read(audioRepositoryProvider).insert(AudioFileModel(
      id: 0,
      title: p.basenameWithoutExtension(source),
      filePath: dest,
      createdAt: DateTime.now(),
    ));
    ref.invalidate(audioFilesProvider);
  }

  Future<void> _play(String path, String title) async {
    final player = ref.read(audioPlayerServiceProvider);
    await player.playFile(path, title: title, loop: _loop);
    setState(() => _playingPath = path);
    await ref.read(audioRepositoryProvider).logAudioSession(60);
    ref.invalidate(statisticsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final audioFiles = ref.watch(audioFilesProvider);
    final player = ref.watch(audioPlayerServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Audio Affirmation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FilledButton.icon(
                        onPressed: _isRecording ? _stopRecording : _startRecording,
                        icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                        label: Text(_isRecording ? 'Stop' : 'Record'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _importMp3,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Import MP3'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Loop Playback'),
                    value: _loop,
                    onChanged: (v) => setState(() => _loop = v),
                  ),
                  ListTile(
                    title: const Text('Sleep Timer'),
                    subtitle: Text(_sleepMinutes == 0 ? 'Off' : '$_sleepMinutes menit'),
                    trailing: DropdownButton<int>(
                      value: _sleepMinutes,
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Off')),
                        DropdownMenuItem(value: 15, child: Text('15 min')),
                        DropdownMenuItem(value: 30, child: Text('30 min')),
                        DropdownMenuItem(value: 60, child: Text('60 min')),
                      ],
                      onChanged: (v) {
                        setState(() => _sleepMinutes = v ?? 0);
                        player.setSleepTimer(_sleepMinutes, onComplete: () {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Sleep timer selesai')),
                            );
                          }
                        });
                      },
                    ),
                  ),
                  StreamBuilder(
                    stream: player.player.playerStateStream,
                    builder: (context, snapshot) {
                      final playing = player.player.playing;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(playing ? Icons.pause_circle : Icons.play_circle, size: 48, color: AppColors.primary),
                            onPressed: () => player.togglePlayPause(),
                          ),
                          IconButton(
                            icon: const Icon(Icons.stop_circle, size: 48),
                            onPressed: () => player.stop(),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Daftar Audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          audioFiles.when(
            data: (list) {
              if (list.isEmpty) return const Text('Belum ada file audio');
              return Column(
                children: list.map((file) {
                  final isPlaying = _playingPath == file.filePath;
                  return Card(
                    child: ListTile(
                      leading: Icon(isPlaying ? Icons.graphic_eq : Icons.audiotrack, color: AppColors.primary),
                      title: Text(file.title),
                      subtitle: Text(p.basename(file.filePath)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => _play(file.filePath, file.title),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            onPressed: () async {
                              await ref.read(audioRepositoryProvider).delete(file.id);
                              ref.invalidate(audioFilesProvider);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}
