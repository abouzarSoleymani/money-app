import '../../core/utils/jalali_engine.dart';

enum CreditProviderBrand {
  snappPay,
  digiPay,
  torobPay,
  tapsi,
  tara,
  azkiVam,
  other,
}

enum CreditBillingCycle {
  endOfMonthGrace5, // SnappPay, TorobPay, Tapsi (end of Jalali month + 5 days grace)
  firstToFifth, // DigiPay (1st to 5th of Jalali month)
  customDay,
}

extension CreditProviderBrandExt on CreditProviderBrand {
  String nameFor(bool isPersian) {
    switch (this) {
      case CreditProviderBrand.snappPay:
        return isPersian ? 'اسنپ‌پی' : 'SnappPay';
      case CreditProviderBrand.digiPay:
        return isPersian ? 'دیجی‌پی' : 'DigiPay';
      case CreditProviderBrand.torobPay:
        return isPersian ? 'ترب‌پی' : 'TorobPay';
      case CreditProviderBrand.tapsi:
        return isPersian ? 'تپسی / تپسی‌پی' : 'TapsiPay';
      case CreditProviderBrand.tara:
        return isPersian ? 'تارا' : 'Tara';
      case CreditProviderBrand.azkiVam:
        return isPersian ? 'ازکی‌وام' : 'AzkiVam';
      case CreditProviderBrand.other:
        return isPersian ? 'سایر اعتبارات' : 'Other Credit';
    }
  }

  int get defaultColorValue {
    switch (this) {
      case CreditProviderBrand.snappPay:
        return 0xFF00C853; // Snapp green
      case CreditProviderBrand.digiPay:
        return 0xFF1E88E5; // DigiPay blue
      case CreditProviderBrand.torobPay:
        return 0xFFE53935; // Torob red
      case CreditProviderBrand.tapsi:
        return 0xFFFF6D00; // Tapsi orange
      case CreditProviderBrand.tara:
        return 0xFF8E24AA; // Tara purple
      case CreditProviderBrand.azkiVam:
        return 0xFF00ACC1; // AzkiVam teal
      case CreditProviderBrand.other:
        return 0xFFD4AF37; // Gold
    }
  }

  CreditBillingCycle get defaultBillingCycle {
    switch (this) {
      case CreditProviderBrand.digiPay:
        return CreditBillingCycle.firstToFifth;
      case CreditProviderBrand.azkiVam:
        return CreditBillingCycle.customDay;
      case CreditProviderBrand.snappPay:
      case CreditProviderBrand.torobPay:
      case CreditProviderBrand.tapsi:
      case CreditProviderBrand.tara:
      case CreditProviderBrand.other:
        return CreditBillingCycle.endOfMonthGrace5;
    }
  }

  int get defaultInstallmentsCount {
    switch (this) {
      case CreditProviderBrand.tapsi:
        return 1;
      case CreditProviderBrand.azkiVam:
        return 12;
      case CreditProviderBrand.snappPay:
      case CreditProviderBrand.digiPay:
      case CreditProviderBrand.torobPay:
      case CreditProviderBrand.tara:
      case CreditProviderBrand.other:
        return 4;
    }
  }
}

class CreditWalletModel {
  final String id;
  final String name;
  final CreditProviderBrand brand;
  final double creditLimit;
  final double usedCredit;
  final CreditBillingCycle billingCycle;
  final int dueDay;
  final int graceDays;
  final int colorValue;
  final String bookId;

  const CreditWalletModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.creditLimit,
    this.usedCredit = 0.0,
    CreditBillingCycle? billingCycle,
    this.dueDay = 1,
    this.graceDays = 5,
    int? colorValue,
    this.bookId = 'book_default',
  })  : billingCycle = billingCycle ?? CreditBillingCycle.endOfMonthGrace5,
        colorValue = colorValue ?? 0xFF00C853;

  double get availableCredit => (creditLimit - usedCredit).clamp(0.0, double.infinity);

  double get utilizationRatio =>
      creditLimit > 0 ? (usedCredit / creditLimit).clamp(0.0, 1.0) : 0.0;

  String billingRuleLabel(bool isPersian) {
    switch (billingCycle) {
      case CreditBillingCycle.endOfMonthGrace5:
        return isPersian ? 'پایان ماه + ۵ روز مهلت' : 'End of month + 5d grace';
      case CreditBillingCycle.firstToFifth:
        return isPersian ? '۱ تا ۵ هر ماه' : '1st–5th of each month';
      case CreditBillingCycle.customDay:
        return isPersian ? 'روز $dueDay هر ماه' : 'Day $dueDay monthly';
    }
  }

  /// Computes the next statement due date in Jalali calendar for [fromDate].
  DateTime computeNextDueDate(DateTime fromDate, {int monthOffset = 1}) {
    final j = JalaliDate.fromDateTime(fromDate);
    final targetMonth = j.addMonths(monthOffset);
    switch (billingCycle) {
      case CreditBillingCycle.endOfMonthGrace5:
        final lastDay = JalaliDate.daysInMonth(targetMonth.year, targetMonth.month);
        return JalaliDate(targetMonth.year, targetMonth.month, lastDay).toDateTime();
      case CreditBillingCycle.firstToFifth:
        return JalaliDate(targetMonth.year, targetMonth.month, 1).toDateTime();
      case CreditBillingCycle.customDay:
        final maxD = JalaliDate.daysInMonth(targetMonth.year, targetMonth.month);
        return JalaliDate(targetMonth.year, targetMonth.month, dueDay.clamp(1, maxD)).toDateTime();
    }
  }

  CreditWalletModel copyWith({
    String? id,
    String? name,
    CreditProviderBrand? brand,
    double? creditLimit,
    double? usedCredit,
    CreditBillingCycle? billingCycle,
    int? dueDay,
    int? graceDays,
    int? colorValue,
    String? bookId,
  }) {
    return CreditWalletModel(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      creditLimit: creditLimit ?? this.creditLimit,
      usedCredit: usedCredit ?? this.usedCredit,
      billingCycle: billingCycle ?? this.billingCycle,
      dueDay: dueDay ?? this.dueDay,
      graceDays: graceDays ?? this.graceDays,
      colorValue: colorValue ?? this.colorValue,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand.name,
        'creditLimit': creditLimit,
        'usedCredit': usedCredit,
        'billingCycle': billingCycle.name,
        'dueDay': dueDay,
        'graceDays': graceDays,
        'colorValue': colorValue,
        'bookId': bookId,
      };

  factory CreditWalletModel.fromJson(Map<String, dynamic> json) {
    final brand = CreditProviderBrand.values.firstWhere(
      (e) => e.name == json['brand'],
      orElse: () => CreditProviderBrand.other,
    );
    final cycle = CreditBillingCycle.values.firstWhere(
      (e) => e.name == json['billingCycle'],
      orElse: () => brand.defaultBillingCycle,
    );
    return CreditWalletModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: brand,
      creditLimit: (json['creditLimit'] as num).toDouble(),
      usedCredit: (json['usedCredit'] as num?)?.toDouble() ?? 0.0,
      billingCycle: cycle,
      dueDay: json['dueDay'] as int? ?? 1,
      graceDays: json['graceDays'] as int? ?? 5,
      colorValue: json['colorValue'] as int? ?? brand.defaultColorValue,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}

class CreditPurchasePlan {
  final String id;
  final String walletId;
  final String title;
  final double totalAmount;
  final int totalInstallments;
  final int paidInstallments;
  final DateTime createdAt;
  final DateTime nextDueDate;
  final String bookId;

  const CreditPurchasePlan({
    required this.id,
    required this.walletId,
    required this.title,
    required this.totalAmount,
    required this.totalInstallments,
    this.paidInstallments = 0,
    required this.createdAt,
    required this.nextDueDate,
    this.bookId = 'book_default',
  });

  int get remainingInstallments =>
      (totalInstallments - paidInstallments).clamp(0, totalInstallments);

  double get installmentAmount =>
      totalInstallments > 0 ? totalAmount / totalInstallments : totalAmount;

  double get remainingAmount => installmentAmount * remainingInstallments;

  bool get isFullyPaid => paidInstallments >= totalInstallments;

  bool isOverdue([DateTime? now]) {
    if (isFullyPaid) return false;
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final due = DateTime(nextDueDate.year, nextDueDate.month, nextDueDate.day);
    return due.isBefore(today);
  }

  CreditPurchasePlan copyWith({
    String? id,
    String? walletId,
    String? title,
    double? totalAmount,
    int? totalInstallments,
    int? paidInstallments,
    DateTime? createdAt,
    DateTime? nextDueDate,
    String? bookId,
  }) {
    return CreditPurchasePlan(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      title: title ?? this.title,
      totalAmount: totalAmount ?? this.totalAmount,
      totalInstallments: totalInstallments ?? this.totalInstallments,
      paidInstallments: paidInstallments ?? this.paidInstallments,
      createdAt: createdAt ?? this.createdAt,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'walletId': walletId,
        'title': title,
        'totalAmount': totalAmount,
        'totalInstallments': totalInstallments,
        'paidInstallments': paidInstallments,
        'createdAt': createdAt.toIso8601String(),
        'nextDueDate': nextDueDate.toIso8601String(),
        'bookId': bookId,
      };

  factory CreditPurchasePlan.fromJson(Map<String, dynamic> json) {
    return CreditPurchasePlan(
      id: json['id'] as String,
      walletId: json['walletId'] as String,
      title: json['title'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      totalInstallments: json['totalInstallments'] as int? ?? 1,
      paidInstallments: json['paidInstallments'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      nextDueDate: DateTime.parse(json['nextDueDate'] as String),
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}

