import 'dart:math';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/services/score_service.dart';
import 'package:akenpro_cards/core/services/smart_reminder_service.dart';

class AffirmationRepository {
  AffirmationRepository(this._db, this._score, this._smartReminder);

  final DatabaseHelper _db;
  final ScoreService _score;
  final SmartReminderService _smartReminder;
  final _random = Random();

  Future<List<AffirmationModel>> getAll({String? category, String? query}) async {
    final db = await _db.database;
    var where = '1=1';
    final args = <Object>[];
    if (category != null && category.isNotEmpty && category != 'All') {
      where += ' AND category = ?';
      args.add(category);
    }
    if (query != null && query.isNotEmpty) {
      where += ' AND (title_id LIKE ? OR title_en LIKE ? OR content_id LIKE ? OR content_en LIKE ?)';
      args.addAll(['%$query%', '%$query%', '%$query%', '%$query%']);
    }
    final rows = await db.query(
      'affirmation_cards',
      where: where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'is_favorite DESC, title_id ASC',
    );
    return rows.map(AffirmationModel.fromMap).toList();
  }

  Future<AffirmationModel?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'affirmation_cards',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AffirmationModel.fromMap(rows.first);
  }

  Future<AffirmationModel?> getRandom({String? category}) async {
    final all = await getAll(category: category);
    if (all.isEmpty) return null;
    return all[_random.nextInt(all.length)];
  }

  Future<int> insert(AffirmationModel item) async {
    final db = await _db.database;
    final map = Map<String, dynamic>.from(item.toMap())..remove('id');
    return db.insert('affirmation_cards', map);
  }

  Future<void> update(AffirmationModel item) async {
    final db = await _db.database;
    await db.update('affirmation_cards', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('affirmation_cards', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleFavorite(int id) async {
    final item = await getById(id);
    if (item == null) return;
    await update(item.copyWith(
      isFavorite: !item.isFavorite,
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> incrementReadCount(int id) async {
    final item = await getById(id);
    if (item == null) return;
    final db = await _db.database;
    await db.update(
      'affirmation_cards',
      {
        'read_count': item.readCount + 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _score.logActivity('affirmation_read');
    await _smartReminder.logActivity('affirmation_read');
  }

  Future<int> countDefaultCards() async {
    final db = await _db.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as c FROM affirmation_cards WHERE is_default = 1',
    );
    return (result.first['c'] as int?) ?? 0;
  }
}
