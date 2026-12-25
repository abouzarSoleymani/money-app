class PlannedExpenseModel {
  final String id;
  final String title;
  final double amount;
  final DateTime dueDate;
  final String accountId;
  final String categoryId;
  final bool remindMe;
  final bool includeInMonthExpense;
  final bool isCompleted;
  final String? notes;
  final String bookId;

  const PlannedExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.accountId,
    required this.categoryId,
    this.remindMe = true,
    this.includeInMonthExpense = true,
    this.isCompleted = false,
    this.notes,
    this.bookId = 'book_default',
  });

  bool isDueForReminder([DateTime? now]) {
    if (isCompleted || !remindMe) return false;
    final ref = now ?? DateTime.now();
    final windowEnd = DateTime(ref.year, ref.month, ref.day, 23, 59, 59).add(const Duration(days: 3));
    return !dueDate.isAfter(windowEnd);
  }

  bool isOverdue([DateTime? now]) {
    if (isCompleted) return false;
    final ref = now ?? DateTime.now();
    final todayStart = DateTime(ref.year, ref.month, ref.day);
    final dueStart = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueStart.isBefore(todayStart);
  }

  PlannedExpenseModel copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? dueDate,
    String? accountId,
    String? categoryId,
    bool? remindMe,
    bool? includeInMonthExpense,
    bool? isCompleted,
    String? notes,
    String? bookId,
  }) {
    return PlannedExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      remindMe: remindMe ?? this.remindMe,
      includeInMonthExpense: includeInMonthExpense ?? this.includeInMonthExpense,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'accountId': accountId,
      'categoryId': categoryId,
      'remindMe': remindMe,
      'includeInMonthExpense': includeInMonthExpense,
      'isCompleted': isCompleted,
      'notes': notes,
      'bookId': bookId,
    };
  }

  factory PlannedExpenseModel.fromJson(Map<String, dynamic> json) {
    return PlannedExpenseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      dueDate: DateTime.parse(json['dueDate'] as String),
      accountId: json['accountId'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? 'cat_other',
      remindMe: json['remindMe'] as bool? ?? true,
      includeInMonthExpense: json['includeInMonthExpense'] as bool? ?? true,
      isCompleted: json['isCompleted'] as bool? ?? false,
      notes: json['notes'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}

