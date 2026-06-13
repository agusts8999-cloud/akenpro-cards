import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/goal_model.dart';
import 'package:akenpro_cards/core/services/score_service.dart';
import 'package:akenpro_cards/core/services/widget_service.dart';

class GoalRepository {
  GoalRepository(this._db, this._score, this._widget);

  final DatabaseHelper _db;
  final ScoreService _score;
  final WidgetService _widget;

  Future<List<GoalModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('goals', orderBy: 'is_favorite DESC, updated_at DESC');
    return rows.map(GoalModel.fromMap).toList();
  }

  Future<GoalModel?> getFavorite() async {
    final db = await _db.database;
    final rows = await db.query(
      'goals',
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GoalModel.fromMap(rows.first);
  }

  Future<GoalModel?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query('goals', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return GoalModel.fromMap(rows.first);
  }

  Future<int> insert(GoalModel goal) async {
    final db = await _db.database;
    if (goal.isFavorite) {
      await db.update('goals', {'is_favorite': 0});
    }
    final map = Map<String, dynamic>.from(goal.toMap())..remove('id');
    final id = await db.insert('goals', map);
    await _widget.updateWidget();
    return id;
  }

  Future<void> update(GoalModel goal) async {
    final db = await _db.database;
    await db.update('goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
    await _widget.updateWidget();
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
    await _widget.updateWidget();
  }

  Future<void> incrementReadCount(int id) async {
    final db = await _db.database;
    final goal = await getById(id);
    if (goal == null) return;
    await db.update(
      'goals',
      {
        'read_count': goal.readCount + 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _score.logActivity('goal_read');
    await _widget.updateWidget();
  }

  Future<void> toggleFavorite(int id) async {
    final goal = await getById(id);
    if (goal == null) return;
    final db = await _db.database;
    if (!goal.isFavorite) {
      await db.update('goals', {'is_favorite': 0});
    }
    await db.update(
      'goals',
      {
        'is_favorite': goal.isFavorite ? 0 : 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _widget.updateWidget();
  }

  Future<void> updateTodayAction(int id, String action) async {
    final db = await _db.database;
    await db.update(
      'goals',
      {
        'today_action': action,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _widget.updateWidget();
  }
}
