import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/goal_wizard_data.dart';
import 'package:akenpro_cards/core/models/media_library_model.dart';

class PlaylistRepository {
  PlaylistRepository(this._db);

  final DatabaseHelper _db;

  Future<List<PlaylistModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('playlists', orderBy: 'created_at ASC');
    final playlists = <PlaylistModel>[];
    for (final row in rows) {
      final countResult = await db.rawQuery(
        'SELECT COUNT(*) as c FROM playlist_items WHERE playlist_id = ?',
        [row['id']],
      );
      final count = (countResult.first['c'] as int?) ?? 0;
      playlists.add(PlaylistModel.fromMap(row, itemCount: count));
    }
    return playlists;
  }

  Future<List<MediaLibraryModel>> getItems(int playlistId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT m.* FROM media_library m
      INNER JOIN playlist_items pi ON pi.media_id = m.id
      WHERE pi.playlist_id = ?
      ORDER BY pi.sort_order ASC, pi.id ASC
    ''', [playlistId]);
    return rows.map(MediaLibraryModel.fromMap).toList();
  }

  Future<int> create(String name, {String? description}) async {
    final db = await _db.database;
    return db.insert('playlists', {
      'name': name,
      'description': description,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> addItem(int playlistId, int mediaId) async {
    final db = await _db.database;
    final existing = await db.query(
      'playlist_items',
      where: 'playlist_id = ? AND media_id = ?',
      whereArgs: [playlistId, mediaId],
      limit: 1,
    );
    if (existing.isNotEmpty) return;

    final countResult = await db.rawQuery(
      'SELECT COUNT(*) as c FROM playlist_items WHERE playlist_id = ?',
      [playlistId],
    );
    final sortOrder = (countResult.first['c'] as int?) ?? 0;
    await db.insert('playlist_items', {
      'playlist_id': playlistId,
      'media_id': mediaId,
      'sort_order': sortOrder,
    });
  }

  Future<void> removeItem(int playlistId, int mediaId) async {
    final db = await _db.database;
    await db.delete(
      'playlist_items',
      where: 'playlist_id = ? AND media_id = ?',
      whereArgs: [playlistId, mediaId],
    );
  }

  Future<void> delete(int playlistId) async {
    final db = await _db.database;
    await db.delete('playlist_items', where: 'playlist_id = ?', whereArgs: [playlistId]);
    await db.delete('playlists', where: 'id = ?', whereArgs: [playlistId]);
  }
}
