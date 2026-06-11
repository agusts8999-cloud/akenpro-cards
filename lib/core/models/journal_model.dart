class JournalModel {
  const JournalModel({
    required this.id,
    required this.gratitude,
    required this.opportunity,
    required this.lesson,
    required this.tomorrowFocus,
    required this.createdAt,
  });

  final int id;
  final String gratitude;
  final String opportunity;
  final String lesson;
  final String tomorrowFocus;
  final DateTime createdAt;

  factory JournalModel.fromMap(Map<String, dynamic> map) {
    return JournalModel(
      id: map['id'] as int,
      gratitude: map['gratitude'] as String,
      opportunity: map['opportunity'] as String,
      lesson: map['lesson'] as String,
      tomorrowFocus: map['tomorrow_focus'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'gratitude': gratitude,
        'opportunity': opportunity,
        'lesson': lesson,
        'tomorrow_focus': tomorrowFocus,
        'created_at': createdAt.toIso8601String(),
      };
}
