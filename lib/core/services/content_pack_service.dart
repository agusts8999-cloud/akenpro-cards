import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:akenpro_cards/core/database/database_helper.dart';

class ContentPackService {
  ContentPackService(this._db);

  final DatabaseHelper _db;

  Future<int> importFromAsset(String assetPath) async {
    final jsonStr = await rootBundle.loadString(assetPath);
    return importFromJson(jsonStr);
  }

  Future<int> importFromJson(String jsonStr) async {
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();

    final packId = await db.insert('content_packs', {
      'name': data['name'] as String,
      'description': data['description'] as String? ?? '',
      'slug': data['slug'] as String? ?? data['name'].toString().toLowerCase(),
      'created_at': now,
    });

    final cards = data['cards'] as List<dynamic>? ?? [];
    for (final card in cards) {
      final c = card as Map<String, dynamic>;
      await db.insert('affirmation_cards', {
        'title_id': c['title_id'] ?? c['title'],
        'title_en': c['title_en'] ?? c['title_id'] ?? c['title'],
        'content_id': c['content_id'] ?? c['content'],
        'content_en': c['content_en'] ?? c['content_id'] ?? c['content'],
        'category': c['category'] ?? 'PROSPERITY',
        'pack_id': packId,
        'is_default': 1,
        'is_favorite': 0,
        'read_count': 0,
        'created_at': now,
        'updated_at': now,
      });
    }
    return packId;
  }

  Future<List<Map<String, dynamic>>> getAllPacks() async {
    final db = await _db.database;
    return db.query('content_packs', orderBy: 'name ASC');
  }
}
