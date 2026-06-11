import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/audio_file_model.dart';
import 'package:akenpro_cards/core/services/score_service.dart';

class AudioRepository {
  AudioRepository(this._db, this._score);

  final DatabaseHelper _db;
  final ScoreService _score;

  Future<List<AudioFileModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('audio_files', orderBy: 'created_at DESC');
    return rows.map(AudioFileModel.fromMap).toList();
  }

  Future<String> getAudioDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(appDir.path, 'audio'));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir.path;
  }

  Future<int> insert(AudioFileModel item) async {
    final db = await _db.database;
    final map = Map<String, dynamic>.from(item.toMap())..remove('id');
    return db.insert('audio_files', map);
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    final rows = await db.query('audio_files', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isNotEmpty) {
      final path = rows.first['file_path'] as String;
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    await db.delete('audio_files', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> logAudioSession(int durationSeconds) async {
    await _score.logActivity('audio_session', durationSeconds: durationSeconds);
  }
}
