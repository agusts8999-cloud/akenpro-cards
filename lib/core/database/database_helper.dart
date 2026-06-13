import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/database/migrations.dart';
import 'package:akenpro_cards/core/database/seed_data.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;
  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _requiredTables = [
    'users',
    'goals',
    'content_packs',
    'affirmation_cards',
    'vision_board',
    'journal',
    'audio_files',
    'schedules',
    'statistics',
    'activity_log',
    'media_library',
    'playlists',
    'playlist_items',
  ];

  Future<Database> get database async {
    _db ??= await initDatabase();
    return _db!;
  }

  Future<void> reset() async {
    try {
      await _db?.close();
    } catch (_) {}
    _db = null;
    final dbPath = await getDatabasesPath();
    await _deleteDatabaseFile(join(dbPath, AppConstants.dbName));
  }

  Future<Database> initDatabase() async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _openFresh();
    return _db!;
  }

  Future<void> _prepareStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final generation = prefs.getInt(AppConstants.dbStorageGenerationKey) ?? 0;

    if (generation != AppConstants.dbStorageGeneration) {
      debugPrint('Storage generation changed — purging legacy databases.');
      await _purgeAllKnownDatabaseFiles();
      await prefs.remove(AppConstants.dbEncryptionKey);
      await prefs.remove('db_encryption_key');
      await prefs.remove('db_encrypted_migrated');
      await prefs.remove('seed_done');
      await prefs.setInt(
        AppConstants.dbStorageGenerationKey,
        AppConstants.dbStorageGeneration,
      );
      return;
    }

    await _purgeLegacyDatabaseFilesOnly();
  }

  Future<String> _encryptionKey() async {
    final prefs = await SharedPreferences.getInstance();
    var key = prefs.getString(AppConstants.dbEncryptionKey);
    if (key != null && key.isNotEmpty) return key;

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    key = base64UrlEncode(bytes);
    await prefs.setString(AppConstants.dbEncryptionKey, key);
    try {
      await _secureStorage.write(key: AppConstants.dbEncryptionKey, value: key);
    } catch (e) {
      debugPrint('Secure storage write skipped: $e');
    }
    return key;
  }

  Future<Database> _openFresh() async {
    await _prepareStorage();
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    final key = await _encryptionKey();

    try {
      final db = await _openAt(path, key);
      if (await _validateDatabase(db)) return db;
      debugPrint('Database schema invalid — recreating.');
      await db.close();
      await _deleteDatabaseFile(path);
    } catch (e, st) {
      debugPrint('Database open failed: $e\n$st');
      await _deleteDatabaseFile(path);
    }

    final db = await _openAt(path, key);
    if (!await _validateDatabase(db)) {
      throw StateError('Database tidak dapat dibuat ulang.');
    }
    return db;
  }

  Future<Database> _openAt(String path, String key) {
    return openDatabase(
      path,
      password: key,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<bool> _validateDatabase(Database db) async {
    try {
      await db.rawQuery('SELECT 1');
      for (final table in _requiredTables) {
        final rows = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name = ?",
          [table],
        );
        if (rows.isEmpty) return false;
      }
      return true;
    } catch (e) {
      debugPrint('Database validation failed: $e');
      return false;
    }
  }

  Future<void> _purgeLegacyDatabaseFilesOnly() async {
    final dbPath = await getDatabasesPath();
    for (final name in AppConstants.legacyDbFileNames) {
      await _deleteDatabaseFile(join(dbPath, name));
    }
  }

  Future<void> _purgeAllKnownDatabaseFiles() async {
    final dbPath = await getDatabasesPath();
    final names = {
      ...AppConstants.legacyDbFileNames,
      AppConstants.dbName,
    };
    for (final name in names) {
      await _deleteDatabaseFile(join(dbPath, name));
    }
  }

  Future<void> _deleteDatabaseFile(String path) async {
    try {
      await databaseFactory.deleteDatabase(path);
    } catch (_) {}
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final extra = File('$path$suffix');
      if (await extra.exists()) {
        try {
          await extra.delete();
        } catch (_) {}
      }
    }
    final backup = File('$path.bak');
    if (await backup.exists()) {
      try {
        await backup.delete();
      } catch (_) {}
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    for (final sql in Migrations.all) {
      await db.execute(sql);
    }
    await Migrations.seedDefaultPlaylists(db);
    await _seedDatabase(db);
  }

  Future<void> _seedDatabase(Database db) async {
    final now = DateTime.now().toIso8601String();

    final userCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM users'),
        ) ??
        0;
    if (userCount == 0) {
      await db.insert('users', {'name': 'Pengguna', 'created_at': now});
    }

    final goalCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM goals'),
        ) ??
        0;
    if (goalCount == 0) {
      final targetDate = DateTime(
        DateTime.now().year + 1,
        DateTime.now().month,
        DateTime.now().day,
      ).toIso8601String();
      await db.insert('goals', {
        ...SeedData.defaultGoal,
        'target_date': targetDate,
        'created_at': now,
        'updated_at': now,
      });
    }

    final affCount = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM affirmation_cards WHERE is_default = 1',
          ),
        ) ??
        0;
    if (affCount == 0) {
      final defaultPackId = await db.insert('content_packs', {
        ...SeedData.defaultPack,
        'created_at': now,
      });
      final miraclePackId = await db.insert('content_packs', {
        ...SeedData.miraclePack,
        'created_at': now,
      });

      final packSlugToId = {
        'default': defaultPackId,
        'miracle': miraclePackId,
      };

      for (final aff in SeedData.affirmations) {
        final slug = aff['pack_slug']?.toString() ?? 'default';
        await db.insert('affirmation_cards', {
          'title_id': aff['title_id'],
          'title_en': aff['title_en'],
          'content_id': aff['content_id'],
          'content_en': aff['content_en'],
          'category': aff['category'],
          'pack_id': packSlugToId[slug],
          'is_default': 1,
          'is_favorite': 0,
          'read_count': 0,
          'created_at': now,
          'updated_at': now,
        });
      }
    }

    final scheduleCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM schedules'),
        ) ??
        0;
    if (scheduleCount == 0) {
      for (final time in SeedData.defaultReminders) {
        await db.insert('schedules', {
          'reminder_time': time,
          'enabled': 1,
          'created_at': now,
        });
      }
    }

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
      await db.insert(
        'statistics',
        {
          'metric': metric,
          'value': 0,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await _seedMiracleCardsIfNeeded(db);
  }

  Future<void> _seedMiracleCardsIfNeeded(Database db) async {
    final miracleCount = Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) as c FROM affirmation_cards WHERE category = 'MIRACLE'",
          ),
        ) ??
        0;
    if (miracleCount >= 10) return;

    final now = DateTime.now().toIso8601String();
    var miraclePackRows = await db.query(
      'content_packs',
      where: 'slug = ?',
      whereArgs: ['miracle'],
      limit: 1,
    );
    int miraclePackId;
    if (miraclePackRows.isEmpty) {
      miraclePackId = await db.insert('content_packs', {
        ...SeedData.miraclePack,
        'created_at': now,
      });
    } else {
      miraclePackId = miraclePackRows.first['id'] as int;
    }

    for (final aff in SeedData.affirmations.where((a) => a['category'] == 'MIRACLE')) {
      final existing = await db.query(
        'affirmation_cards',
        where: 'title_id = ?',
        whereArgs: [aff['title_id']],
        limit: 1,
      );
      if (existing.isNotEmpty) continue;
      await db.insert('affirmation_cards', {
        'title_id': aff['title_id'],
        'title_en': aff['title_en'],
        'content_id': aff['content_id'],
        'content_en': aff['content_en'],
        'category': aff['category'],
        'pack_id': miraclePackId,
        'is_default': 1,
        'is_favorite': 0,
        'read_count': 0,
        'created_at': now,
        'updated_at': now,
      });
    }
  }
}
