import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';

enum TtsVoiceMode { normal, master }

class TtsPlaybackInfo {
  const TtsPlaybackInfo({
    this.isPlaying = false,
    this.title,
    this.text,
    this.affirmationId,
    this.mode = TtsVoiceMode.master,
  });

  final bool isPlaying;
  final String? title;
  final String? text;
  final int? affirmationId;
  final TtsVoiceMode mode;

  TtsPlaybackInfo copyWith({
    bool? isPlaying,
    String? title,
    String? text,
    int? affirmationId,
    TtsVoiceMode? mode,
  }) {
    return TtsPlaybackInfo(
      isPlaying: isPlaying ?? this.isPlaying,
      title: title ?? this.title,
      text: text ?? this.text,
      affirmationId: affirmationId ?? this.affirmationId,
      mode: mode ?? this.mode,
    );
  }
}

class TtsService {
  TtsService() {
    _tts.setCompletionHandler(_onUtteranceComplete);
    _tts.setCancelHandler(_onUtteranceCancelled);
    _tts.setErrorHandler((msg) {
      debugPrint('TTS error: $msg');
      _finishPlayback();
    });
  }

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  final _playbackController = StreamController<TtsPlaybackInfo>.broadcast();
  Stream<TtsPlaybackInfo> get playbackStream => _playbackController.stream;

  TtsPlaybackInfo _playback = const TtsPlaybackInfo();
  TtsPlaybackInfo get playback => _playback;

  final List<({int id, String title, String content})> _queue = [];
  bool _loopQueue = false;
  int _queueIndex = 0;

  static const double masterPitch = 0.52;
  static const double masterRate = 0.36;
  static const double normalPitch = 1.0;
  static const double normalRate = 0.45;

  void _emit(TtsPlaybackInfo info) {
    _playback = info;
    _playbackController.add(info);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(AppConstants.ttsLanguageKey) ?? 'id-ID';
    await _tts.setVolume(1.0);
    await setLanguage(lang);
    _initialized = true;
  }

  Future<void> setLanguage(String languageCode) async {
    await _tts.setLanguage(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.ttsLanguageKey, languageCode);
    await _applyVoiceMode(TtsVoiceMode.master, languageCode);
  }

  Future<void> _applyVoiceMode(TtsVoiceMode mode, [String? languageCode]) async {
    final prefs = await SharedPreferences.getInstance();
    final lang = languageCode ?? prefs.getString(AppConstants.ttsLanguageKey) ?? 'id-ID';

    if (mode == TtsVoiceMode.master) {
      await _tts.setPitch(masterPitch);
      await _tts.setSpeechRate(masterRate);
      await _selectMasterVoice(lang);
    } else {
      await _tts.setPitch(normalPitch);
      await _tts.setSpeechRate(normalRate);
    }
  }

  Future<void> _selectMasterVoice(String languageCode) async {
    try {
      final voicesRaw = await _tts.getVoices;
      final voices = _parseVoices(voicesRaw);
      final selected = _pickMasterVoice(voices, languageCode);
      if (selected != null) {
        await _tts.setVoice(selected);
        debugPrint('Master voice selected: ${selected['name']}');
      }
    } catch (e) {
      debugPrint('Voice selection skipped: $e');
    }
  }

  List<Map<String, String>> _parseVoices(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((v) => Map<String, String>.from(v as Map))
        .where((v) => v['name'] != null)
        .toList();
  }

  Map<String, String>? _pickMasterVoice(
    List<Map<String, String>> voices,
    String languageCode,
  ) {
    final langPrefix = languageCode.split('-').first.toLowerCase();
    final localeMatches = voices.where((v) {
      final locale = (v['locale'] ?? '').toLowerCase();
      return locale.contains(langPrefix);
    }).toList();

    final pool = localeMatches.isNotEmpty ? localeMatches : voices;

    const malePatterns = [
      'male',
      'laki',
      'pria',
      'wavenet-d',
      'wavenet-b',
      'local',
      'network',
    ];

    for (final pattern in malePatterns) {
      for (final voice in pool) {
        final name = (voice['name'] ?? '').toLowerCase();
        if (name.contains(pattern)) return voice;
      }
    }

    return pool.isNotEmpty ? pool.first : null;
  }

  /// Suara Master: pria berumur, intonasi berat — khusus afirmasi.
  Future<void> speakAffirmation({
    required String text,
    String? title,
    int? affirmationId,
  }) async {
    _queue.clear();
    _loopQueue = false;
    await _speakInternal(
      text: text,
      title: title,
      affirmationId: affirmationId,
      mode: TtsVoiceMode.master,
    );
  }

  Future<void> speakGoal(String text) async {
    _queue.clear();
    _loopQueue = false;
    await _speakInternal(text: text, mode: TtsVoiceMode.normal);
  }

  Future<void> speak(String text) => speakAffirmation(text: text);

  Future<void> playQueue(
    List<({int id, String title, String content})> items, {
    bool loop = false,
    int startIndex = 0,
  }) async {
    if (items.isEmpty) return;
    _queue
      ..clear()
      ..addAll(items);
    _loopQueue = loop;
    _queueIndex = startIndex.clamp(0, items.length - 1);
    final item = _queue[_queueIndex];
    await _speakInternal(
      text: item.content,
      title: item.title,
      affirmationId: item.id,
      mode: TtsVoiceMode.master,
    );
  }

  Future<void> _speakInternal({
    required String text,
    String? title,
    int? affirmationId,
    required TtsVoiceMode mode,
  }) async {
    await initialize();
    await _tts.stop();
    await _applyVoiceMode(mode);
    _emit(TtsPlaybackInfo(
      isPlaying: true,
      title: title,
      text: text,
      affirmationId: affirmationId,
      mode: mode,
    ));
    await _tts.speak(text);
  }

  void _onUtteranceComplete() {
    if (_queue.isNotEmpty && _queueIndex < _queue.length - 1) {
      _queueIndex++;
      final item = _queue[_queueIndex];
      _speakInternal(
        text: item.content,
        title: item.title,
        affirmationId: item.id,
        mode: TtsVoiceMode.master,
      );
      return;
    }
    if (_queue.isNotEmpty && _loopQueue) {
      _queueIndex = 0;
      final item = _queue[_queueIndex];
      _speakInternal(
        text: item.content,
        title: item.title,
        affirmationId: item.id,
        mode: TtsVoiceMode.master,
      );
      return;
    }
    _finishPlayback();
  }

  void _onUtteranceCancelled() => _finishPlayback();

  void _finishPlayback() {
    _emit(_playback.copyWith(isPlaying: false));
  }

  Future<void> stop() async {
    _queue.clear();
    _loopQueue = false;
    await _tts.stop();
    _finishPlayback();
  }

  Future<void> previewMasterVoice() async {
    await speakAffirmation(
      title: 'Suara Master',
      text:
          'Saya adalah magnet bagi peluang, keberhasilan, dan kemakmuran. Setiap hari pendapatan saya bertambah melalui berbagai sumber yang positif dan bermanfaat.',
    );
  }

  Future<dynamic> getLanguages() => _tts.getLanguages;

  void dispose() {
    _playbackController.close();
  }
}
