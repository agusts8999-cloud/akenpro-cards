import 'package:akenpro_cards/core/database/database_helper.dart';

class StatisticsRepository {
  StatisticsRepository(this._db);

  final DatabaseHelper _db;

  Future<double> getMetric(String metric) async {
    final db = await _db.database;
    final rows = await db.query(
      'statistics',
      where: 'metric = ?',
      whereArgs: [metric],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return (rows.first['value'] as num).toDouble();
  }

  Future<Map<String, double>> getAllMetrics() async {
    final db = await _db.database;
    final rows = await db.query('statistics');
    return {
      for (final row in rows)
        row['metric'] as String: (row['value'] as num).toDouble(),
    };
  }

  Future<List<Map<String, dynamic>>> getActivityByPeriod(String period) async {
    final db = await _db.database;
    final now = DateTime.now();
    DateTime start;
    switch (period) {
      case 'weekly':
        start = now.subtract(const Duration(days: 7));
      case 'monthly':
        start = now.subtract(const Duration(days: 30));
      default:
        start = now.subtract(const Duration(days: 1));
    }
    return db.query(
      'activity_log',
      where: 'created_at >= ?',
      whereArgs: [start.toIso8601String()],
      orderBy: 'created_at ASC',
    );
  }

  Future<List<Map<String, Object>>> getDailyChartData(int days) async {
    final db = await _db.database;
    final start = DateTime.now().subtract(Duration(days: days));
    final rows = await db.query(
      'activity_log',
      where: 'created_at >= ?',
      whereArgs: [start.toIso8601String()],
    );
    final map = <String, int>{};
    for (final row in rows) {
      final date = DateTime.parse(row['created_at'] as String);
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + (row['points'] as int? ?? 0);
    }
    return map.entries.map((e) => {'label': e.key, 'value': e.value}).toList();
  }
}
