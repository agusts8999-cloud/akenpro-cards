class AudioFileModel {
  const AudioFileModel({
    required this.id,
    required this.title,
    required this.filePath,
    this.duration = 0,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String filePath;
  final int duration;
  final DateTime createdAt;

  factory AudioFileModel.fromMap(Map<String, dynamic> map) {
    return AudioFileModel(
      id: map['id'] as int,
      title: map['title'] as String,
      filePath: map['file_path'] as String,
      duration: map['duration'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'file_path': filePath,
        'duration': duration,
        'created_at': createdAt.toIso8601String(),
      };
}
