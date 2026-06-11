class VisionBoardModel {
  const VisionBoardModel({
    required this.id,
    required this.imagePath,
    this.description,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final int id;
  final String imagePath;
  final String? description;
  final int sortOrder;
  final DateTime createdAt;

  factory VisionBoardModel.fromMap(Map<String, dynamic> map) {
    return VisionBoardModel(
      id: map['id'] as int,
      imagePath: map['image_path'] as String,
      description: map['description'] as String?,
      sortOrder: map['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'image_path': imagePath,
        'description': description,
        'sort_order': sortOrder,
        'created_at': createdAt.toIso8601String(),
      };
}
