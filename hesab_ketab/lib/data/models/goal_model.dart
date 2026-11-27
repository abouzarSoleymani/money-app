class GoalModel {
  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadlineDate;
  final int colorValue;
  final int iconCodePoint;
  final String? notes;
  final String bookId;

  const GoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0,
    this.deadlineDate,
    required this.colorValue,
    required this.iconCodePoint,
    this.notes,
    this.bookId = 'book_default',
  });

  double get progressRatio => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  double get remainingAmount => (targetAmount - currentAmount).clamp(0.0, double.infinity);
  bool get isAchieved => currentAmount >= targetAmount;

  GoalModel copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadlineDate,
    int? colorValue,
    int? iconCodePoint,
    String? notes,
    String? bookId,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadlineDate: deadlineDate ?? this.deadlineDate,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      notes: notes ?? this.notes,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'deadlineDate': deadlineDate?.toIso8601String(),
      'colorValue': colorValue,
      'iconCodePoint': iconCodePoint,
      'notes': notes,
      'bookId': bookId,
    };
  }

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] as String,
      title: json['title'] as String,
      targetAmount: (json['targetAmount'] as num).toDouble(),
      currentAmount: (json['currentAmount'] as num?)?.toDouble() ?? 0.0,
      deadlineDate: json['deadlineDate'] != null ? DateTime.parse(json['deadlineDate'] as String) : null,
      colorValue: json['colorValue'] as int? ?? 0xFFE0B94A,
      iconCodePoint: json['iconCodePoint'] as int? ?? 0xe59c,
      notes: json['notes'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
