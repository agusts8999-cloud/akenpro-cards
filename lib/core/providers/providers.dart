import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/models/media_library_model.dart';
import 'package:akenpro_cards/core/repositories/affirmation_repository.dart';
import 'package:akenpro_cards/core/repositories/audio_repository.dart';
import 'package:akenpro_cards/core/repositories/goal_repository.dart';
import 'package:akenpro_cards/core/repositories/journal_repository.dart';
import 'package:akenpro_cards/core/repositories/media_library_repository.dart';
import 'package:akenpro_cards/core/repositories/playlist_repository.dart';
import 'package:akenpro_cards/core/repositories/schedule_repository.dart';
import 'package:akenpro_cards/core/repositories/statistics_repository.dart';
import 'package:akenpro_cards/core/repositories/vision_board_repository.dart';
import 'package:akenpro_cards/core/services/app_lock_service.dart';
import 'package:akenpro_cards/core/services/audio_player_service.dart';
import 'package:akenpro_cards/core/services/cloud_service.dart';
import 'package:akenpro_cards/core/services/content_pack_service.dart';
import 'package:akenpro_cards/core/services/goal_generator_service.dart';
import 'package:akenpro_cards/core/services/locale_service.dart';
import 'package:akenpro_cards/core/services/media_file_service.dart';
import 'package:akenpro_cards/core/services/notification_service.dart';
import 'package:akenpro_cards/core/services/premium_service.dart';
import 'package:akenpro_cards/core/services/privacy_service.dart';
import 'package:akenpro_cards/core/services/score_service.dart';
import 'package:akenpro_cards/core/services/smart_reminder_service.dart';
import 'package:akenpro_cards/core/services/tts_service.dart';
import 'package:akenpro_cards/core/services/widget_service.dart';

final databaseProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);

final localeServiceProvider = Provider<LocaleService>((ref) => LocaleService());

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref.watch(localeServiceProvider));
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._service) : super(const Locale('id')) {
    _load();
  }

  final LocaleService _service;

  Future<void> _load() async {
    state = await _service.resolveLocale();
  }

  Future<void> setLocale(Locale locale) async {
    await _service.setLocale(locale);
    state = locale;
  }
}

final scoreServiceProvider = Provider<ScoreService>((ref) {
  return ScoreService(ref.watch(databaseProvider));
});

final smartReminderServiceProvider = Provider<SmartReminderService>((ref) {
  return SmartReminderService(ref.watch(databaseProvider));
});

final widgetServiceProvider = Provider<WidgetService>((ref) {
  return WidgetService(ref.watch(databaseProvider));
});

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(
    ref.watch(databaseProvider),
    ref.watch(scoreServiceProvider),
    ref.watch(widgetServiceProvider),
  );
});

final affirmationRepositoryProvider = Provider<AffirmationRepository>((ref) {
  return AffirmationRepository(
    ref.watch(databaseProvider),
    ref.watch(scoreServiceProvider),
    ref.watch(smartReminderServiceProvider),
  );
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository(
    ref.watch(databaseProvider),
    ref.watch(scoreServiceProvider),
  );
});

final visionBoardRepositoryProvider = Provider<VisionBoardRepository>((ref) {
  return VisionBoardRepository(ref.watch(databaseProvider));
});

final audioRepositoryProvider = Provider<AudioRepository>((ref) {
  return AudioRepository(
    ref.watch(databaseProvider),
    ref.watch(scoreServiceProvider),
  );
});

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepository(ref.watch(databaseProvider));
});

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepository(ref.watch(databaseProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    ref.watch(scheduleRepositoryProvider),
    ref.watch(affirmationRepositoryProvider),
    ref.watch(goalRepositoryProvider),
    ref.watch(smartReminderServiceProvider),
    ref.watch(localeServiceProvider),
  );
});

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.dispose);
  return service;
});

final ttsPlaybackProvider = StreamProvider<TtsPlaybackInfo>((ref) {
  final service = ref.watch(ttsServiceProvider);
  return service.playbackStream;
});

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService();
  ref.onDispose(service.dispose);
  return service;
});

final appLockServiceProvider = Provider<AppLockService>((ref) => AppLockService());

final premiumServiceProvider = Provider<PremiumService>((ref) => PremiumService());

final privacyServiceProvider = Provider<PrivacyService>((ref) => PrivacyService());

final cloudServiceProvider = Provider<CloudService>((ref) => CloudService());

final contentPackServiceProvider = Provider<ContentPackService>((ref) {
  return ContentPackService(ref.watch(databaseProvider));
});

final mediaFileServiceProvider = Provider<MediaFileService>((ref) => MediaFileService());

final youtubeMetadataServiceProvider = Provider<YoutubeMetadataService>((ref) => YoutubeMetadataService());

final goalGeneratorServiceProvider = Provider<GoalGeneratorService>((ref) => GoalGeneratorService());

final smartGoalAnalyzerProvider = Provider<SmartGoalAnalyzer>((ref) => SmartGoalAnalyzer());

final mediaLibraryRepositoryProvider = Provider<MediaLibraryRepository>((ref) {
  return MediaLibraryRepository(
    ref.watch(databaseProvider),
    ref.watch(scoreServiceProvider),
    ref.watch(mediaFileServiceProvider),
  );
});

final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  return PlaylistRepository(ref.watch(databaseProvider));
});

typedef MediaQueryParams = ({String? category, String? mediaType, String? query});

final mediaLibraryProvider = FutureProvider.autoDispose
    .family<List<MediaLibraryModel>, MediaQueryParams>((ref, params) async {
  return ref.watch(mediaLibraryRepositoryProvider).getAll(
        category: params.category,
        mediaType: params.mediaType,
        query: params.query,
      );
});

final mediaItemProvider = FutureProvider.autoDispose.family<MediaLibraryModel?, int>((ref, id) async {
  return ref.watch(mediaLibraryRepositoryProvider).getById(id);
});

final playlistsProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(playlistRepositoryProvider).getAll();
});

final playlistItemsProvider = FutureProvider.autoDispose.family((ref, int playlistId) async {
  return ref.watch(playlistRepositoryProvider).getItems(playlistId);
});

final nightMediaRecommendationsProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(mediaLibraryRepositoryProvider).getNightRecommendations();
});

final dailyMediaPickProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(mediaLibraryRepositoryProvider).getDailyPick();
});

final isPremiumProvider = FutureProvider<bool>((ref) async {
  return ref.watch(premiumServiceProvider).isPremium();
});

final goalsProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(goalRepositoryProvider).getAll();
});

final favoriteGoalProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(goalRepositoryProvider).getFavorite();
});

final affirmationsProvider = FutureProvider.autoDispose
    .family<List<AffirmationModel>, ({String? category, String? query})>((ref, params) async {
  return ref.watch(affirmationRepositoryProvider).getAll(
        category: params.category,
        query: params.query,
      );
});

final journalsProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(journalRepositoryProvider).getAll();
});

final visionBoardProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(visionBoardRepositoryProvider).getAll();
});

final audioFilesProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(audioRepositoryProvider).getAll();
});

final schedulesProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(scheduleRepositoryProvider).getAll();
});

final statisticsProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(statisticsRepositoryProvider).getAllMetrics();
});

final chartDataProvider = FutureProvider.autoDispose.family((ref, String period) async {
  final days = period == 'monthly' ? 30 : period == 'weekly' ? 7 : 1;
  return ref.watch(statisticsRepositoryProvider).getDailyChartData(days);
});
