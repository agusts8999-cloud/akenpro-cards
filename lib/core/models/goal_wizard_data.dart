class PlaylistModel {
  const PlaylistModel({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    this.itemCount = 0,
  });

  final int id;
  final String name;
  final String? description;
  final DateTime createdAt;
  final int itemCount;

  factory PlaylistModel.fromMap(Map<String, dynamic> map, {int itemCount = 0}) {
    return PlaylistModel(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      itemCount: itemCount,
    );
  }
}

class GoalWizardData {
  const GoalWizardData({
    this.area = 'Finansial',
    this.desiredOutcome = '',
    this.whyImportant = '',
    this.timeframe = '1 tahun',
    this.customTargetDate,
    this.benefits = '',
    this.beneficiaries = '',
    this.obstacles = '',
    this.firstAction = '',
    this.commitment = 7,
    this.advancedMode = false,
  });

  final String area;
  final String desiredOutcome;
  final String whyImportant;
  final String timeframe;
  final DateTime? customTargetDate;
  final String benefits;
  final String beneficiaries;
  final String obstacles;
  final String firstAction;
  final int commitment;
  final bool advancedMode;

  GoalWizardData copyWith({
    String? area,
    String? desiredOutcome,
    String? whyImportant,
    String? timeframe,
    DateTime? customTargetDate,
    String? benefits,
    String? beneficiaries,
    String? obstacles,
    String? firstAction,
    int? commitment,
    bool? advancedMode,
  }) {
    return GoalWizardData(
      area: area ?? this.area,
      desiredOutcome: desiredOutcome ?? this.desiredOutcome,
      whyImportant: whyImportant ?? this.whyImportant,
      timeframe: timeframe ?? this.timeframe,
      customTargetDate: customTargetDate ?? this.customTargetDate,
      benefits: benefits ?? this.benefits,
      beneficiaries: beneficiaries ?? this.beneficiaries,
      obstacles: obstacles ?? this.obstacles,
      firstAction: firstAction ?? this.firstAction,
      commitment: commitment ?? this.commitment,
      advancedMode: advancedMode ?? this.advancedMode,
    );
  }

  DateTime resolveTargetDate() {
    if (timeframe == 'Custom' && customTargetDate != null) {
      return customTargetDate!;
    }
    final now = DateTime.now();
    return switch (timeframe) {
      '3 bulan' => now.add(const Duration(days: 90)),
      '6 bulan' => now.add(const Duration(days: 180)),
      '1 tahun' => now.add(const Duration(days: 365)),
      '3 tahun' => now.add(const Duration(days: 365 * 3)),
      '5 tahun' => now.add(const Duration(days: 365 * 5)),
      _ => now.add(const Duration(days: 365)),
    };
  }

  String mapAreaToCategory() {
    return switch (area) {
      'Finansial' => 'Financial',
      'Bisnis' => 'Business',
      'Karier' => 'Personal',
      'Kesehatan' => 'Health',
      'Keluarga' => 'Family',
      'Spiritual' => 'Spiritual',
      'Pendidikan' => 'Personal',
      _ => 'Personal',
    };
  }
}

class SmartGoalAnalysis {
  const SmartGoalAnalysis({
    required this.score,
    required this.isClear,
    required this.isMeasurable,
    required this.hasDeadline,
    required this.isRealistic,
    required this.isInspiring,
    required this.feedback,
  });

  final int score;
  final bool isClear;
  final bool isMeasurable;
  final bool hasDeadline;
  final bool isRealistic;
  final bool isInspiring;
  final List<String> feedback;
}
