import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/vision_board_model.dart';

class VisionBoardRepository {
  VisionBoardRepository(this._db);

  final DatabaseHelper _db;

  Future<List<VisionBoardModel>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('vision_board', orderBy: 'sort_order ASC, created_at DESC');
    return rows.map(VisionBoardModel.fromMap).toList();
  }

  Future<String> copyImageToAppDir(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final visionDir = Directory(p.join(appDir.path, 'vision_board'));
    if (!await visionDir.exists()) {
      await visionDir.create(recursive: true);
    }
    final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(sourcePath)}';
    final destPath = p.join(visionDir.path, fileName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<int> insert(VisionBoardModel item) async {
    final db = await _db.database;
    final map = Map<String, dynamic>.from(item.toMap())..remove('id');
    return db.insert('vision_board', map);
  }

  Future<void> updateOrder(List<VisionBoardModel> items) async {
    final db = await _db.database;
    final batch = db.batch();
    for (var i = 0; i < items.length; i++) {
      batch.update(
        'vision_board',
        {'sort_order': i},
        where: 'id = ?',
        whereArgs: [items[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    final rows = await db.query('vision_board', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isNotEmpty) {
      final path = rows.first['image_path'] as String;
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    await db.delete('vision_board', where: 'id = ?', whereArgs: [id]);
  }
}
