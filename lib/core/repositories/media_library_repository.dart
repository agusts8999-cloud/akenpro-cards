import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/media_library_model.dart';
import 'package:akenpro_cards/core/services/media_file_service.dart';
import 'package:akenpro_cards/core/services/score_service.dart';

class MediaLibraryRepository {
  MediaLibraryRepository(this._db, this._score, this._files);

  final DatabaseHelper _db;
  final ScoreService _score;
  final MediaFileService _files;

  Future<List<MediaLibraryModel>> getAll({
    String? category,
    String? mediaType,
    String? query,
    bool favoritesOnly = false,
  }) async {
    final db = await _db.database;
    final where = <String>[];
    final args = <Object>[];

    if (category != null && category.isNotEmpty && category != 'All') {
      where.add('category = ?');
      args.add(category);
    }
    if (mediaType != null && mediaType.isNotEmpty) {
      where.add('media_type = ?');
      args.add(mediaType);
    }
    if (favoritesOnly) {
      where.add('is_favorite = 1');
    }
    if (query != null && query.isNotEmpty) {
      where.add('(title LIKE ? OR description LIKE ? OR channel_name LIKE ?)');
      args.addAll(['%$query%', '%$query%', '%$query%']);
    }

    final rows = await db.query(
      'media_library',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'is_favorite DESC, created_at DESC',
    );
    return rows.map(MediaLibraryModel.fromMap).toList();
  }

  Future<MediaLibraryModel?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query('media_library', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return MediaLibraryModel.fromMap(rows.first);
  }

  Future<int> countAll() async {
    final db = await _db.database;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM media_library');
    return (result.first['c'] as int?) ?? 0;
  }

  Future<int> insert(MediaLibraryModel item) async {
    final db = await _db.database;
    final map = Map<String, dynamic>.from(item.toMap())..remove('id');
    return db.insert('media_library', map);
  }

  Future<void> update(MediaLibraryModel item) async {
    final db = await _db.database;
    await db.update('media_library', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> delete(int id) async {
    final item = await getById(id);
    if (item == null) return;
    await _files.deleteFile(item.filePath);
    final db = await _db.database;
    await db.delete('playlist_items', where: 'media_id = ?', whereArgs: [id]);
    await db.delete('media_library', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleFavorite(int id) async {
    final item = await getById(id);
    if (item == null) return;
    await update(item.copyWith(isFavorite: !item.isFavorite));
  }

  Future<void> updatePlaybackPosition(int id, int positionSeconds) async {
    final item = await getById(id);
    if (item == null) return;
    await update(item.copyWith(playbackPosition: positionSeconds));
  }

  Future<String> importFile(String sourcePath, String mediaType) {
    return _files.copyToMediaDir(sourcePath, mediaType);
  }

  Future<void> logMediaSession() async {
    await _score.logActivity('media_session');
  }

  Future<List<MediaLibraryModel>> getNightRecommendations() async {
    final db = await _db.database;
    final nightCategories = ['Spiritual', 'Miracle', 'Motivation', 'Goal Setting'];
    final rows = await db.query(
      'media_library',
      where: 'category IN (${List.filled(nightCategories.length, '?').join(',')})',
      whereArgs: nightCategories,
      orderBy: 'is_favorite DESC, created_at DESC',
      limit: 6,
    );
    return rows.map(MediaLibraryModel.fromMap).toList();
  }

  Future<MediaLibraryModel?> getDailyPick() async {
    final all = await getAll();
    if (all.isEmpty) return null;
    final index = DateTime.now().day % all.length;
    return all[index];
  }
}
