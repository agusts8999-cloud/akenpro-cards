import 'package:flutter/material.dart';

class AffirmationModel {
  const AffirmationModel({
    required this.id,
    required this.titleId,
    required this.titleEn,
    required this.contentId,
    required this.contentEn,
    required this.category,
    this.packId,
    this.isDefault = false,
    this.isFavorite = false,
    this.readCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String titleId;
  final String titleEn;
  final String contentId;
  final String contentEn;
  final String category;
  final int? packId;
  final bool isDefault;
  final bool isFavorite;
  final int readCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  String titleFor(Locale locale) {
    if (locale.languageCode == 'en' && titleEn.isNotEmpty) return titleEn;
    return titleId;
  }

  String contentFor(Locale locale) {
    if (locale.languageCode == 'en' && contentEn.isNotEmpty) return contentEn;
    return contentId;
  }

  String get title => titleId;
  String get content => contentId;

  factory AffirmationModel.fromMap(Map<String, dynamic> map) {
    return AffirmationModel(
      id: map['id'] as int,
      titleId: (map['title_id'] ?? map['title']) as String,
      titleEn: (map['title_en'] ?? map['title_id'] ?? map['title']) as String,
      contentId: (map['content_id'] ?? map['content']) as String,
      contentEn: (map['content_en'] ?? map['content_id'] ?? map['content']) as String,
      category: map['category'] as String,
      packId: map['pack_id'] as int?,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      readCount: map['read_count'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title_id': titleId,
        'title_en': titleEn,
        'content_id': contentId,
        'content_en': contentEn,
        'category': category,
        'pack_id': packId,
        'is_default': isDefault ? 1 : 0,
        'is_favorite': isFavorite ? 1 : 0,
        'read_count': readCount,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  AffirmationModel copyWith({
    int? id,
    String? titleId,
    String? titleEn,
    String? contentId,
    String? contentEn,
    String? category,
    int? packId,
    bool? isDefault,
    bool? isFavorite,
    int? readCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AffirmationModel(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      titleEn: titleEn ?? this.titleEn,
      contentId: contentId ?? this.contentId,
      contentEn: contentEn ?? this.contentEn,
      category: category ?? this.category,
      packId: packId ?? this.packId,
      isDefault: isDefault ?? this.isDefault,
      isFavorite: isFavorite ?? this.isFavorite,
      readCount: readCount ?? this.readCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
