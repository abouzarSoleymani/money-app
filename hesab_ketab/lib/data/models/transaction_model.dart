enum TransactionType {
  expense,
  income,
  transfer,
  debtRepayment,
}

class TransactionModel {
  final String id;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final String accountId;
  final String? targetAccountId; // Used for transfer
  final String? personId;        // Used for debt or contact association
  final DateTime date;
  final String jalaliDate;       // Format: YYYY/MM/DD
  final String? description;
  final List<String> tags;
  final bool isRecurring;
  final String? recurringRuleId;
  final String? receiptPath;
  final String bookId;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.accountId,
    this.targetAccountId,
    this.personId,
    required this.date,
    required this.jalaliDate,
    this.description,
    this.tags = const [],
    this.isRecurring = false,
    this.recurringRuleId,
    this.receiptPath,
    this.bookId = 'book_default',
  });

  TransactionModel copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? categoryId,
    String? accountId,
    String? targetAccountId,
    String? personId,
    DateTime? date,
    String? jalaliDate,
    String? description,
    List<String>? tags,
    bool? isRecurring,
    String? recurringRuleId,
    String? receiptPath,
    String? bookId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      targetAccountId: targetAccountId ?? this.targetAccountId,
      personId: personId ?? this.personId,
      date: date ?? this.date,
      jalaliDate: jalaliDate ?? this.jalaliDate,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringRuleId: recurringRuleId ?? this.recurringRuleId,
      receiptPath: receiptPath ?? this.receiptPath,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'categoryId': categoryId,
      'accountId': accountId,
      'targetAccountId': targetAccountId,
      'personId': personId,
      'date': date.toIso8601String(),
      'jalaliDate': jalaliDate,
      'description': description,
      'tags': tags,
      'isRecurring': isRecurring,
      'recurringRuleId': recurringRuleId,
      'receiptPath': receiptPath,
      'bookId': bookId,
    };
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'] as String? ?? 'cat_other_exp',
      accountId: json['accountId'] as String? ?? '',
      targetAccountId: json['targetAccountId'] as String?,
      personId: json['personId'] as String?,
      date: DateTime.parse(json['date'] as String),
      jalaliDate: json['jalaliDate'] as String? ?? '',
      description: json['description'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isRecurring: json['isRecurring'] as bool? ?? false,
      recurringRuleId: json['recurringRuleId'] as String?,
      receiptPath: json['receiptPath'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
