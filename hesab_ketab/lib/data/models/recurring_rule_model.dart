import 'transaction_model.dart';

enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  yearly,
}

class RecurringRuleModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final RecurrenceFrequency frequency;
  final int interval; // e.g. every 1 month
  final int? dayOfMonth; // e.g. 25th of month for salary
  final String accountId;
  final String categoryId;
  final DateTime? lastTriggerDate;
  final bool isActive;
  final String bookId;

  const RecurringRuleModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.frequency,
    this.interval = 1,
    this.dayOfMonth,
    required this.accountId,
    required this.categoryId,
    this.lastTriggerDate,
    this.isActive = true,
    this.bookId = 'book_default',
  });

  RecurringRuleModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    RecurrenceFrequency? frequency,
    int? interval,
    int? dayOfMonth,
    String? accountId,
    String? categoryId,
    DateTime? lastTriggerDate,
    bool? isActive,
    String? bookId,
  }) {
    return RecurringRuleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      lastTriggerDate: lastTriggerDate ?? this.lastTriggerDate,
      isActive: isActive ?? this.isActive,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'frequency': frequency.name,
      'interval': interval,
      'dayOfMonth': dayOfMonth,
      'accountId': accountId,
      'categoryId': categoryId,
      'lastTriggerDate': lastTriggerDate?.toIso8601String(),
      'isActive': isActive,
      'bookId': bookId,
    };
  }

  factory RecurringRuleModel.fromJson(Map<String, dynamic> json) {
    return RecurringRuleModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      frequency: RecurrenceFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => RecurrenceFrequency.monthly,
      ),
      interval: (json['interval'] as num?)?.toInt() ?? 1,
      dayOfMonth: (json['dayOfMonth'] as num?)?.toInt(),
      accountId: json['accountId'] as String,
      categoryId: json['categoryId'] as String,
      lastTriggerDate: json['lastTriggerDate'] != null
          ? DateTime.parse(json['lastTriggerDate'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
