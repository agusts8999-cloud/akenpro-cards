import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/repositories/affirmation_repository.dart';
import 'package:akenpro_cards/core/repositories/audio_repository.dart';
import 'package:akenpro_cards/core/repositories/goal_repository.dart';
import 'package:akenpro_cards/core/repositories/journal_repository.dart';
import 'package:akenpro_cards/core/repositories/schedule_repository.dart';
import 'package:akenpro_cards/core/repositories/statistics_repository.dart';
import 'package:akenpro_cards/core/repositories/vision_board_repository.dart';
import 'package:akenpro_cards/core/services/app_lock_service.dart';
import 'package:akenpro_cards/core/services/audio_player_service.dart';
import 'package:akenpro_cards/core/services/notification_service.dart';
import 'package:akenpro_cards/core/services/score_service.dart';
import 'package:akenpro_cards/core/services/tts_service.dart';
import 'package:akenpro_cards/core/services/widget_service.dart';

final databaseProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);

final scoreServiceProvider = Provider<ScoreService>((ref) {
  return ScoreService(ref.watch(databaseProvider));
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
