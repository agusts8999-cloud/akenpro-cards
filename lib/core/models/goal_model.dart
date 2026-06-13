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
    this.whyImportant,
    this.benefits,
    this.beneficiaries,
    this.obstacles,
    this.firstAction,
    this.commitment = 5,
    this.smartScore = 0,
    this.wizardArea,
    this.todayAction,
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
  final String? whyImportant;
  final String? benefits;
  final String? beneficiaries;
  final String? obstacles;
  final String? firstAction;
  final int commitment;
  final int smartScore;
  final String? wizardArea;
  final String? todayAction;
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
      whyImportant: map['why_important'] as String?,
      benefits: map['benefits'] as String?,
      beneficiaries: map['beneficiaries'] as String?,
      obstacles: map['obstacles'] as String?,
      firstAction: map['first_action'] as String?,
      commitment: map['commitment'] as int? ?? 5,
      smartScore: map['smart_score'] as int? ?? 0,
      wizardArea: map['wizard_area'] as String?,
      todayAction: map['today_action'] as String?,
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
        'why_important': whyImportant,
        'benefits': benefits,
        'beneficiaries': beneficiaries,
        'obstacles': obstacles,
        'first_action': firstAction,
        'commitment': commitment,
        'smart_score': smartScore,
        'wizard_area': wizardArea,
        'today_action': todayAction,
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
    String? whyImportant,
    String? benefits,
    String? beneficiaries,
    String? obstacles,
    String? firstAction,
    int? commitment,
    int? smartScore,
    String? wizardArea,
    String? todayAction,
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
      whyImportant: whyImportant ?? this.whyImportant,
      benefits: benefits ?? this.benefits,
      beneficiaries: beneficiaries ?? this.beneficiaries,
      obstacles: obstacles ?? this.obstacles,
      firstAction: firstAction ?? this.firstAction,
      commitment: commitment ?? this.commitment,
      smartScore: smartScore ?? this.smartScore,
      wizardArea: wizardArea ?? this.wizardArea,
      todayAction: todayAction ?? this.todayAction,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
