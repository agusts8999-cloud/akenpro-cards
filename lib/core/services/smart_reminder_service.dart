import 'package:akenpro_cards/core/database/database_helper.dart';

class SmartReminderService {
  SmartReminderService(this._db);

  final DatabaseHelper _db;

  Future<void> logActivity(String type) async {
    final db = await _db.database;
    await db.insert('activity_log', {
      'activity_type': type,
      'points': 0,
      'duration_seconds': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<String>> getBestReminderTimes({int count = 4}) async {
    final db = await _db.database;
    final rows = await db.query(
      'activity_log',
      where: "activity_type IN ('app_open', 'goal_read', 'affirmation_read')",
      orderBy: 'created_at DESC',
      limit: 500,
    );

    if (rows.length < 5) {
      return ['06:00', '12:00', '18:00', '22:00'];
    }

    final hourCounts = List<int>.filled(24, 0);
    for (final row in rows) {
      final dt = DateTime.parse(row['created_at'] as String);
      hourCounts[dt.hour]++;
    }

    final indexed = List.generate(24, (i) => (hour: i, count: hourCounts[i]));
    indexed.sort((a, b) => b.count.compareTo(a.count));

    final times = <String>[];
    for (final entry in indexed) {
      if (entry.count == 0) continue;
      final h = entry.hour.toString().padLeft(2, '0');
      times.add('$h:00');
      if (times.length >= count) break;
    }

    if (times.length < count) {
      for (final fallback in ['06:00', '12:00', '18:00', '22:00']) {
        if (!times.contains(fallback)) times.add(fallback);
        if (times.length >= count) break;
      }
    }
    return times;
  }
}
