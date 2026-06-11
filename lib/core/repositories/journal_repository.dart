import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/journal_model.dart';
import 'package:akenpro_cards/core/services/score_service.dart';

class JournalRepository {
  JournalRepository(this._db, this._score);

  final DatabaseHelper _db;
  final ScoreService _score;

  Future<List<JournalModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('journal', orderBy: 'created_at DESC');
    return rows.map(JournalModel.fromMap).toList();
  }

  Future<JournalModel?> getToday() async {
    final db = await _db.database;
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day).toIso8601String();
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
    final rows = await db.query(
      'journal',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [start, end],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return JournalModel.fromMap(rows.first);
  }

  Future<int> insert(JournalModel entry) async {
    final db = await _db.database;
    final map = Map<String, dynamic>.from(entry.toMap())..remove('id');
    final id = await db.insert('journal', map);
    await _score.logActivity('journal_entry');
    return id;
  }

  Future<void> update(JournalModel entry) async {
    final db = await _db.database;
    await db.update('journal', entry.toMap(), where: 'id = ?', whereArgs: [entry.id]);
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('journal', where: 'id = ?', whereArgs: [id]);
  }
}
