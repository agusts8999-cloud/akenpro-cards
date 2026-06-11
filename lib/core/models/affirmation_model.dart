class AffirmationModel {
  const AffirmationModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.isDefault = false,
    this.isFavorite = false,
    this.readCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String content;
  final String category;
  final bool isDefault;
  final bool isFavorite;
  final int readCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AffirmationModel.fromMap(Map<String, dynamic> map) {
    return AffirmationModel(
      id: map['id'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
      category: map['category'] as String,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      readCount: map['read_count'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'is_default': isDefault ? 1 : 0,
        'is_favorite': isFavorite ? 1 : 0,
        'read_count': readCount,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  AffirmationModel copyWith({
    int? id,
    String? title,
    String? content,
    String? category,
    bool? isDefault,
    bool? isFavorite,
    int? readCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AffirmationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      isDefault: isDefault ?? this.isDefault,
      isFavorite: isFavorite ?? this.isFavorite,
      readCount: readCount ?? this.readCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
