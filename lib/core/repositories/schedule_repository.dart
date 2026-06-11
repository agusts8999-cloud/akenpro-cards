import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/schedule_model.dart';

class ScheduleRepository {
  ScheduleRepository(this._db);

  final DatabaseHelper _db;

  Future<List<ScheduleModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('schedules', orderBy: 'reminder_time ASC');
    return rows.map(ScheduleModel.fromMap).toList();
  }

  Future<int> insert(ScheduleModel schedule) async {
    final db = await _db.database;
    final map = Map<String, dynamic>.from(schedule.toMap())..remove('id');
    return db.insert('schedules', map);
  }

  Future<void> update(ScheduleModel schedule) async {
    final db = await _db.database;
    await db.update('schedules', schedule.toMap(), where: 'id = ?', whereArgs: [schedule.id]);
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleEnabled(int id, bool enabled) async {
    final db = await _db.database;
    await db.update('schedules', {'enabled': enabled ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }
}
