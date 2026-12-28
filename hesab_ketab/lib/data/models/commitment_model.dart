import '../../core/utils/jalali_engine.dart';

enum CommitmentType {
  insuranceService,
  installmentPurchase,
  familyFund,
  custom,
}

enum PaymentFrequency {
  monthly,
  bimonthly,
  quarterly,
  yearly,
}

extension CommitmentTypeExt on CommitmentType {
  String nameFor(bool isPersian) {
    switch (this) {
      case CommitmentType.insuranceService:
        return isPersian ? 'بیمه و خدمات' : 'Insurance & Services';
      case CommitmentType.installmentPurchase:
        return isPersian ? 'خرید قسطی' : 'Installment Purchase';
      case CommitmentType.familyFund:
        return isPersian ? 'صندوق و وام خانگی' : 'Family Fund';
      case CommitmentType.custom:
        return isPersian ? 'سایر تعهدات' : 'Custom Commitment';
    }
  }

  int get defaultColorValue {
    switch (this) {
      case CommitmentType.insuranceService:
        return 0xFF0288D1; // Blue
      case CommitmentType.installmentPurchase:
        return 0xFF8E24AA; // Purple
      case CommitmentType.familyFund:
        return 0xFF00897B; // Teal
      case CommitmentType.custom:
        return 0xFFD4AF37; // Gold
    }
  }
}

extension PaymentFrequencyExt on PaymentFrequency {
  int get monthStep {
    switch (this) {
      case PaymentFrequency.monthly:
        return 1;
      case PaymentFrequency.bimonthly:
        return 2;
      case PaymentFrequency.quarterly:
        return 3;
      case PaymentFrequency.yearly:
        return 12;
    }
  }

  String labelFor(bool isPersian) {
    switch (this) {
      case PaymentFrequency.monthly:
        return isPersian ? 'ماهانه' : 'Monthly';
      case PaymentFrequency.bimonthly:
        return isPersian ? 'دوماهه' : 'Every 2 Months';
      case PaymentFrequency.quarterly:
        return isPersian ? 'فصلی (۳ ماهه)' : 'Quarterly';
      case PaymentFrequency.yearly:
        return isPersian ? 'سالانه' : 'Yearly';
    }
  }
}

class CommitmentInstallment {
  final int index; // 1-based
  final DateTime dueDate;
  final double amount;
  final bool isPaid;
  final DateTime? paidDate;
  final String? accountId;

  const CommitmentInstallment({
    required this.index,
    required this.dueDate,
    required this.amount,
    this.isPaid = false,
    this.paidDate,
    this.accountId,
  });

  bool isOverdue([DateTime? now]) {
    if (isPaid) return false;
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today);
  }

  CommitmentInstallment copyWith({
    int? index,
    DateTime? dueDate,
    double? amount,
    bool? isPaid,
    DateTime? paidDate,
    bool clearPaidDate = false,
    String? accountId,
  }) {
    return CommitmentInstallment(
      index: index ?? this.index,
      dueDate: dueDate ?? this.dueDate,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
      paidDate: clearPaidDate ? null : (paidDate ?? this.paidDate),
      accountId: accountId ?? this.accountId,
    );
  }

  Map<String, dynamic> toJson() => {
        'index': index,
        'dueDate': dueDate.toIso8601String(),
        'amount': amount,
        'isPaid': isPaid,
        'paidDate': paidDate?.toIso8601String(),
        'accountId': accountId,
      };

  factory CommitmentInstallment.fromJson(Map<String, dynamic> json) {
    return CommitmentInstallment(
      index: json['index'] as int,
      dueDate: DateTime.parse(json['dueDate'] as String),
      amount: (json['amount'] as num).toDouble(),
      isPaid: json['isPaid'] as bool? ?? false,
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate'] as String) : null,
      accountId: json['accountId'] as String?,
    );
  }
}

class CommitmentModel {
  final String id;
  final String bookId;
  final String title;
  final CommitmentType type;
  final String? counterparty;
  final String? notes;
  final String categoryId;
  final String? defaultAccountId;
  final PaymentFrequency frequency;
  final DateTime startDate;
  final DateTime? customEndDate;
  final double upfrontPayment;
  final List<CommitmentInstallment> installments;

  // Family Fund / ROSCA fields
  final double totalPotAmount;
  final int? winningTurn;
  final bool hasWon;
  final DateTime? wonDate;
  final String? wonAccountId;

  const CommitmentModel({
    required this.id,
    this.bookId = 'book_default',
    required this.title,
    required this.type,
    this.counterparty,
    this.notes,
    this.categoryId = 'cat_other_exp',
    this.defaultAccountId,
    this.frequency = PaymentFrequency.monthly,
    required this.startDate,
    this.customEndDate,
    this.upfrontPayment = 0.0,
    required this.installments,
    this.totalPotAmount = 0.0,
    this.winningTurn,
    this.hasWon = false,
    this.wonDate,
    this.wonAccountId,
  });

  static List<CommitmentInstallment> generateSchedule({
    required DateTime startDate,
    required int count,
    required double installmentAmount,
    required PaymentFrequency frequency,
  }) {
    final safeCount = count < 1 ? 1 : count;
    final startJ = JalaliDate.fromDateTime(startDate);
    return List.generate(safeCount, (i) {
      final targetJ = startJ.addMonths(i * frequency.monthStep);
      final maxD = JalaliDate.daysInMonth(targetJ.year, targetJ.month);
      final clampedJ = JalaliDate(targetJ.year, targetJ.month, startJ.day.clamp(1, maxD));
      return CommitmentInstallment(
        index: i + 1,
        dueDate: clampedJ.toDateTime(),
        amount: installmentAmount,
      );
    });
  }

  int get totalInstallments => installments.length;
  int get paidInstallmentsCount => installments.where((i) => i.isPaid).length;
  int get remainingInstallmentsCount => installments.where((i) => !i.isPaid).length;
  double get paidInstallmentsAmount =>
      installments.where((i) => i.isPaid).fold(0.0, (acc, i) => acc + i.amount);
  double get remainingAmount =>
      installments.where((i) => !i.isPaid).fold(0.0, (acc, i) => acc + i.amount);
  double get totalCommitmentAmount =>
      upfrontPayment + installments.fold(0.0, (acc, i) => acc + i.amount);
  bool get isCompleted => installments.isNotEmpty && remainingInstallmentsCount == 0;
  double get progressRatio =>
      totalInstallments > 0 ? (paidInstallmentsCount / totalInstallments) : 0.0;

  CommitmentInstallment? get nextUnpaidInstallment {
    for (final item in installments) {
      if (!item.isPaid) return item;
    }
    return null;
  }

  DateTime get effectiveEndDate {
    if (customEndDate != null) return customEndDate!;
    if (installments.isNotEmpty) return installments.last.dueDate;
    return startDate;
  }

  bool isOverdue([DateTime? now]) {
    final next = nextUnpaidInstallment;
    return next != null && next.isOverdue(now);
  }

  /// Net Worth impact:
  /// - Family fund BEFORE winning: paid installments are an asset/saving (+).
  /// - Family fund AFTER winning OR any other commitment: remaining installments are a liability (-).
  double get netWorthAssetContribution =>
      (type == CommitmentType.familyFund && !hasWon) ? paidInstallmentsAmount : 0.0;

  double get netWorthDebtContribution =>
      (type == CommitmentType.familyFund && !hasWon) ? 0.0 : remainingAmount;

  CommitmentModel copyWith({
    String? id,
    String? bookId,
    String? title,
    CommitmentType? type,
    String? counterparty,
    String? notes,
    String? categoryId,
    String? defaultAccountId,
    PaymentFrequency? frequency,
    DateTime? startDate,
    DateTime? customEndDate,
    bool clearCustomEndDate = false,
    double? upfrontPayment,
    List<CommitmentInstallment>? installments,
    double? totalPotAmount,
    int? winningTurn,
    bool? hasWon,
    DateTime? wonDate,
    String? wonAccountId,
  }) {
    return CommitmentModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      type: type ?? this.type,
      counterparty: counterparty ?? this.counterparty,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      defaultAccountId: defaultAccountId ?? this.defaultAccountId,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      customEndDate: clearCustomEndDate ? null : (customEndDate ?? this.customEndDate),
      upfrontPayment: upfrontPayment ?? this.upfrontPayment,
      installments: installments ?? this.installments,
      totalPotAmount: totalPotAmount ?? this.totalPotAmount,
      winningTurn: winningTurn ?? this.winningTurn,
      hasWon: hasWon ?? this.hasWon,
      wonDate: wonDate ?? this.wonDate,
      wonAccountId: wonAccountId ?? this.wonAccountId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'title': title,
        'type': type.name,
        'counterparty': counterparty,
        'notes': notes,
        'categoryId': categoryId,
        'defaultAccountId': defaultAccountId,
        'frequency': frequency.name,
        'startDate': startDate.toIso8601String(),
        'customEndDate': customEndDate?.toIso8601String(),
        'upfrontPayment': upfrontPayment,
        'installments': installments.map((e) => e.toJson()).toList(),
        'totalPotAmount': totalPotAmount,
        'winningTurn': winningTurn,
        'hasWon': hasWon,
        'wonDate': wonDate?.toIso8601String(),
        'wonAccountId': wonAccountId,
      };

  factory CommitmentModel.fromJson(Map<String, dynamic> json) {
    final type = CommitmentType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => CommitmentType.custom,
    );
    final freq = PaymentFrequency.values.firstWhere(
      (e) => e.name == json['frequency'],
      orElse: () => PaymentFrequency.monthly,
    );
    return CommitmentModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String? ?? 'book_default',
      title: json['title'] as String,
      type: type,
      counterparty: json['counterparty'] as String?,
      notes: json['notes'] as String?,
      categoryId: json['categoryId'] as String? ?? 'cat_other_exp',
      defaultAccountId: json['defaultAccountId'] as String?,
      frequency: freq,
      startDate: DateTime.parse(json['startDate'] as String),
      customEndDate: json['customEndDate'] != null ? DateTime.parse(json['customEndDate'] as String) : null,
      upfrontPayment: (json['upfrontPayment'] as num?)?.toDouble() ?? 0.0,
      installments: (json['installments'] as List<dynamic>?)
              ?.map((e) => CommitmentInstallment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalPotAmount: (json['totalPotAmount'] as num?)?.toDouble() ?? 0.0,
      winningTurn: json['winningTurn'] as int?,
      hasWon: json['hasWon'] as bool? ?? false,
      wonDate: json['wonDate'] != null ? DateTime.parse(json['wonDate'] as String) : null,
      wonAccountId: json['wonAccountId'] as String?,
    );
  }
}

