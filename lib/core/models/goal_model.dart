class GoalModel {
  const GoalModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.targetAmount = 0,
    this.targetDate,
    this.isFavorite = false,
    this.readCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String content;
  final String category;
  final double targetAmount;
  final DateTime? targetDate;
  final bool isFavorite;
  final int readCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory GoalModel.fromMap(Map<String, dynamic> map) {
    return GoalModel(
      id: map['id'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
      category: map['category'] as String,
      targetAmount: (map['target_amount'] as num?)?.toDouble() ?? 0,
      targetDate: map['target_date'] != null
          ? DateTime.tryParse(map['target_date'] as String)
          : null,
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
        'target_amount': targetAmount,
        'target_date': targetDate?.toIso8601String(),
        'is_favorite': isFavorite ? 1 : 0,
        'read_count': readCount,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  GoalModel copyWith({
    int? id,
    String? title,
    String? content,
    String? category,
    double? targetAmount,
    DateTime? targetDate,
    bool? isFavorite,
    int? readCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      targetAmount: targetAmount ?? this.targetAmount,
      targetDate: targetDate ?? this.targetDate,
      isFavorite: isFavorite ?? this.isFavorite,
      readCount: readCount ?? this.readCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
