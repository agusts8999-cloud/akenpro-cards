import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/database/migrations.dart';
import 'package:akenpro_cards/core/database/seed_data.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    final db = await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    await _seedIfNeeded(db);
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    for (final sql in Migrations.all) {
      await db.execute(sql);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    for (var v = oldVersion + 1; v <= newVersion; v++) {
      // Future migrations go here.
    }
  }

  Future<void> _seedIfNeeded(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppConstants.seedDoneKey) == true) return;

    final now = DateTime.now().toIso8601String();
    final defaultAffirmations = await db.query(
      'affirmation_cards',
      where: 'is_default = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (defaultAffirmations.isNotEmpty) {
      await prefs.setBool(AppConstants.seedDoneKey, true);
      return;
    }

    await db.insert('users', {'name': 'Pengguna', 'created_at': now});

    await db.insert('goals', {
      ...SeedData.defaultGoal,
      'created_at': now,
      'updated_at': now,
    });

    for (final aff in SeedData.affirmations) {
      await db.insert('affirmation_cards', {
        ...aff,
        'is_default': 1,
        'is_favorite': 0,
        'read_count': 0,
        'created_at': now,
        'updated_at': now,
      });
    }

    for (final time in SeedData.defaultReminders) {
      await db.insert('schedules', {
        'reminder_time': time,
        'enabled': 1,
        'created_at': now,
      });
    }

    await db.insert('content_packs', {
      'name': 'Default Pack',
      'description': 'Konten default AkenPro Cards',
      'created_at': now,
    });

    const metrics = [
      'total_goal_reads',
      'total_affirmation_reads',
      'total_journal_entries',
      'listening_duration',
      'reading_duration',
      'prosperity_score',
      'current_streak',
      'best_streak',
    ];
    for (final metric in metrics) {
      await db.insert('statistics', {
        'metric': metric,
        'value': 0,
        'updated_at': now,
      });
    }

    await prefs.setBool(AppConstants.seedDoneKey, true);
  }
}
