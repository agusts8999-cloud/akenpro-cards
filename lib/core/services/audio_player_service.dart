import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

class AudioPlayerService {
  AudioPlayerService();

  AudioPlayer? _player;
  Timer? _sleepTimer;
  bool _backgroundReady = false;

  AudioPlayer get player {
    _player ??= AudioPlayer();
    return _player!;
  }

  Future<void> initialize() async {
    if (_backgroundReady) return;
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.akenpro.cards.audio',
        androidNotificationChannelName: 'Audio Affirmation',
        androidNotificationOngoing: true,
      ).timeout(const Duration(seconds: 8));
      _backgroundReady = true;
    } catch (e, st) {
      debugPrint('Audio background init failed: $e\n$st');
    }
  }

  Future<void> playFile(String path, {String title = 'Affirmation', bool loop = false}) async {
    await initialize();
    await player.setAudioSource(
      AudioSource.file(
        path,
        tag: MediaItem(
          id: path,
          title: title,
          artist: 'AkenPro Cards',
        ),
      ),
    );
    await player.setLoopMode(loop ? LoopMode.one : LoopMode.off);
    await player.play();
  }

  Future<void> pause() => player.pause();
  Future<void> stop() => player.stop();
  Future<void> togglePlayPause() {
    if (player.playing) return player.pause();
    return player.play();
  }

  void setSleepTimer(int minutes, {void Function()? onComplete}) {
    _sleepTimer?.cancel();
    if (minutes <= 0) return;
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await stop();
      onComplete?.call();
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
  }

  void dispose() {
    _sleepTimer?.cancel();
    _player?.dispose();
    _player = null;
  }
}
