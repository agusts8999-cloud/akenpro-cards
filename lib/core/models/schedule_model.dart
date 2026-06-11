class ScheduleModel {
  const ScheduleModel({
    required this.id,
    required this.reminderTime,
    this.enabled = true,
    required this.createdAt,
  });

  final int id;
  final String reminderTime;
  final bool enabled;
  final DateTime createdAt;

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int,
      reminderTime: map['reminder_time'] as String,
      enabled: (map['enabled'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'reminder_time': reminderTime,
        'enabled': enabled ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };
}
