import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/database/database_helper.dart';

class ScoreService {
  ScoreService(this._db);

  final DatabaseHelper _db;

  int pointsFor(String activityType) {
    switch (activityType) {
      case 'goal_read':
        return AppConstants.scoreGoalRead;
      case 'affirmation_read':
        return AppConstants.scoreAffirmationRead;
      case 'journal_entry':
        return AppConstants.scoreJournalEntry;
      case 'audio_session':
        return AppConstants.scoreAudioSession;
      case 'media_session':
        return AppConstants.scoreMediaSession;
      default:
        return 0;
    }
  }

  String metricFor(String activityType) {
    switch (activityType) {
      case 'goal_read':
        return 'total_goal_reads';
      case 'affirmation_read':
        return 'total_affirmation_reads';
      case 'journal_entry':
        return 'total_journal_entries';
      case 'audio_session':
        return 'listening_duration';
      case 'media_session':
        return 'listening_duration';
      default:
        return '';
    }
  }

  Future<void> logActivity(
    String activityType, {
    int durationSeconds = 0,
  }) async {
    final db = await _db.database;
    final now = DateTime.now();
    final points = pointsFor(activityType);

    await db.insert('activity_log', {
      'activity_type': activityType,
      'points': points,
      'duration_seconds': durationSeconds,
      'created_at': now.toIso8601String(),
    });

    final metric = metricFor(activityType);
    if (metric.isNotEmpty) {
      final rows = await db.query(
        'statistics',
        where: 'metric = ?',
        whereArgs: [metric],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final current = (rows.first['value'] as num).toDouble();
        final increment = activityType == 'audio_session' ? durationSeconds.toDouble() : 1.0;
        await db.update(
          'statistics',
          {
            'value': current + increment,
            'updated_at': now.toIso8601String(),
          },
          where: 'metric = ?',
          whereArgs: [metric],
        );
      }
    }

    if (points > 0) {
      final scoreRows = await db.query(
        'statistics',
        where: 'metric = ?',
        whereArgs: ['prosperity_score'],
        limit: 1,
      );
      if (scoreRows.isNotEmpty) {
        final current = (scoreRows.first['value'] as num).toDouble();
        await db.update(
          'statistics',
          {
            'value': current + points,
            'updated_at': now.toIso8601String(),
          },
          where: 'metric = ?',
          whereArgs: ['prosperity_score'],
        );
      }
    }

    await _updateStreak(db, now);
  }

  Future<void> _updateStreak(dynamic db, DateTime now) async {
    final today = DateTime(now.year, now.month, now.day);
    final todayStart = today.toIso8601String();
    final todayEnd = today.add(const Duration(days: 1)).toIso8601String();

    final todayActivities = await db.query(
      'activity_log',
      where: 'created_at >= ? AND created_at < ?',
      whereArgs: [todayStart, todayEnd],
      limit: 1,
    );
    if (todayActivities.isEmpty) return;

    final streakRows = await db.query(
      'statistics',
      where: 'metric = ?',
      whereArgs: ['current_streak'],
      limit: 1,
    );
    final bestRows = await db.query(
      'statistics',
      where: 'metric = ?',
      whereArgs: ['best_streak'],
      limit: 1,
    );

    var currentStreak = streakRows.isNotEmpty
        ? (streakRows.first['value'] as num).toInt()
        : 0;
    var bestStreak = bestRows.isNotEmpty
        ? (bestRows.first['value'] as num).toInt()
        : 0;

    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayStart = yesterday.toIso8601String();
    final yesterdayEnd = today.toIso8601String();
    final yesterdayActivities = await db.query(
      'activity_log',
      where: 'created_at >= ? AND created_at < ?',
      whereArgs: [yesterdayStart, yesterdayEnd],
      limit: 1,
    );

    if (yesterdayActivities.isNotEmpty) {
      currentStreak += 1;
    } else {
      currentStreak = 1;
    }

    if (currentStreak > bestStreak) {
      bestStreak = currentStreak;
    }

    await db.update(
      'statistics',
      {'value': currentStreak, 'updated_at': now.toIso8601String()},
      where: 'metric = ?',
      whereArgs: ['current_streak'],
    );
    await db.update(
      'statistics',
      {'value': bestStreak, 'updated_at': now.toIso8601String()},
      where: 'metric = ?',
      whereArgs: ['best_streak'],
    );
  }

  String getLevelName(double score) {
    for (var i = AppConstants.levelThresholds.length - 1; i >= 0; i--) {
      if (score >= AppConstants.levelThresholds[i]) {
        return AppConstants.levelNames[i.clamp(0, AppConstants.levelNames.length - 1)];
      }
    }
    return AppConstants.levelNames.first;
  }
}
