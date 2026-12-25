import '../../core/utils/jalali_engine.dart';

class LoanModel {
  final String id;
  final String name;
  final double principal;
  final int totalInstallments;
  final int paidInstallments;
  final double installmentAmount;
  final double statedApr;
  final double calculatedImpliedApr;
  final DateTime startDate;
  final int dueDay; // Day of the month (1-31) when installment is due
  final DateTime? customEndDate;
  final String? lenderName;
  final String? accountId;
  final String bookId;

  const LoanModel({
    required this.id,
    required this.name,
    required this.principal,
    required this.totalInstallments,
    this.paidInstallments = 0,
    required this.installmentAmount,
    this.statedApr = 0.0,
    required this.calculatedImpliedApr,
    required this.startDate,
    this.dueDay = 5,
    this.customEndDate,
    this.lenderName,
    this.accountId,
    this.bookId = 'book_default',
  });

  int get remainingInstallments => totalInstallments - paidInstallments;
  double get totalLoanCost => installmentAmount * totalInstallments;
  double get totalPaidSoFar => installmentAmount * paidInstallments;
  double get remainingDebt => installmentAmount * remainingInstallments;
  double get totalInterestCost => totalLoanCost - principal;
  bool get isFullyPaid => paidInstallments >= totalInstallments;
  double get progressRatio => totalInstallments > 0 ? (paidInstallments / totalInstallments) : 0.0;

  /// Computes the Gregorian date for an installment at [installmentOffset] (0 = 1st installment)
  /// from [startDate], shifting the 1st installment to next month if [dueDay] already passed in
  /// [startDate]'s month, and clamping [dueDay] to the actual length of the target month.
  static DateTime computeGregorianInstallmentDate(DateTime startDate, int installmentOffset, int dueDay) {
    final startMonthDays = DateTime(startDate.year, startDate.month + 1, 0).day;
    final clampedStartDue = dueDay.clamp(1, startMonthDays);
    final firstOffset = clampedStartDue < startDate.day ? 1 : 0;
    final firstOfTarget = DateTime(startDate.year, startDate.month + firstOffset + installmentOffset, 1);
    final daysInMonth = DateTime(firstOfTarget.year, firstOfTarget.month + 1, 0).day;
    return DateTime(firstOfTarget.year, firstOfTarget.month, dueDay.clamp(1, daysInMonth));
  }

  /// Computes the Jalali date for an installment at [installmentOffset] (0 = 1st installment)
  /// from [startDate], shifting the 1st installment to next month if [dueDay] already passed in
  /// [startDate]'s month, and clamping [dueDay] to the actual length of the target month.
  static JalaliDate computeJalaliInstallmentDate(DateTime startDate, int installmentOffset, int dueDay) {
    final startJ = JalaliDate.fromDateTime(startDate);
    final startMonthDays = JalaliDate.daysInMonth(startJ.year, startJ.month);
    final clampedStartDue = dueDay.clamp(1, startMonthDays);
    final firstOffset = clampedStartDue < startJ.day ? 1 : 0;
    final baseJ = startJ.addMonths(firstOffset + installmentOffset);
    final maxD = JalaliDate.daysInMonth(baseJ.year, baseJ.month);
    return JalaliDate(baseJ.year, baseJ.month, dueDay.clamp(1, maxD));
  }

  int get _lastInstallmentOffset => totalInstallments > 0 ? totalInstallments - 1 : 0;

  DateTime get endDate => customEndDate ?? computeGregorianInstallmentDate(startDate, _lastInstallmentOffset, dueDay);

  DateTime get nextDueDate => computeGregorianInstallmentDate(startDate, paidInstallments, dueDay);

  String get jalaliStartDate => JalaliDate.fromDateTime(startDate).formatShort();
  String get jalaliEndDate => customEndDate != null
      ? JalaliDate.fromDateTime(customEndDate!).formatShort()
      : computeJalaliInstallmentDate(startDate, _lastInstallmentOffset, dueDay).formatShort();
  String get jalaliNextDueDate => computeJalaliInstallmentDate(startDate, paidInstallments, dueDay).formatShort();

  bool isOverdueAt([DateTime? now, bool isJalali = true]) {
    if (isFullyPaid) return false;
    final ref = now ?? DateTime.now();
    final todayStart = DateTime(ref.year, ref.month, ref.day);
    final dueDt = isJalali
        ? computeJalaliInstallmentDate(startDate, paidInstallments, dueDay).toDateTime()
        : nextDueDate;
    final dueStart = DateTime(dueDt.year, dueDt.month, dueDt.day);
    return dueStart.isBefore(todayStart);
  }

  bool get isOverdue => isOverdueAt();

  int overdueDaysAt([DateTime? now, bool isJalali = true]) {
    if (!isOverdueAt(now, isJalali)) return 0;
    final ref = now ?? DateTime.now();
    final todayStart = DateTime(ref.year, ref.month, ref.day);
    final dueDt = isJalali
        ? computeJalaliInstallmentDate(startDate, paidInstallments, dueDay).toDateTime()
        : nextDueDate;
    final dueStart = DateTime(dueDt.year, dueDt.month, dueDt.day);
    return todayStart.difference(dueStart).inDays;
  }

  int get overdueDays => overdueDaysAt();

  LoanModel copyWith({
    String? id,
    String? name,
    double? principal,
    int? totalInstallments,
    int? paidInstallments,
    double? installmentAmount,
    double? statedApr,
    double? calculatedImpliedApr,
    DateTime? startDate,
    int? dueDay,
    DateTime? customEndDate,
    bool clearCustomEndDate = false,
    String? lenderName,
    String? accountId,
    String? bookId,
  }) {
    return LoanModel(
      id: id ?? this.id,
      name: name ?? this.name,
      principal: principal ?? this.principal,
      totalInstallments: totalInstallments ?? this.totalInstallments,
      paidInstallments: paidInstallments ?? this.paidInstallments,
      installmentAmount: installmentAmount ?? this.installmentAmount,
      statedApr: statedApr ?? this.statedApr,
      calculatedImpliedApr: calculatedImpliedApr ?? this.calculatedImpliedApr,
      startDate: startDate ?? this.startDate,
      dueDay: dueDay ?? this.dueDay,
      customEndDate: clearCustomEndDate ? null : (customEndDate ?? this.customEndDate),
      lenderName: lenderName ?? this.lenderName,
      accountId: accountId ?? this.accountId,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'principal': principal,
      'totalInstallments': totalInstallments,
      'paidInstallments': paidInstallments,
      'installmentAmount': installmentAmount,
      'statedApr': statedApr,
      'calculatedImpliedApr': calculatedImpliedApr,
      'startDate': startDate.toIso8601String(),
      'dueDay': dueDay,
      'customEndDate': customEndDate?.toIso8601String(),
      'lenderName': lenderName,
      'accountId': accountId,
      'bookId': bookId,
    };
  }

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    final startDate = DateTime.parse(json['startDate'] as String);
    return LoanModel(
      id: json['id'] as String,
      name: json['name'] as String,
      principal: (json['principal'] as num).toDouble(),
      totalInstallments: (json['totalInstallments'] as num).toInt(),
      paidInstallments: (json['paidInstallments'] as num?)?.toInt() ?? 0,
      installmentAmount: (json['installmentAmount'] as num).toDouble(),
      statedApr: (json['statedApr'] as num?)?.toDouble() ?? 0.0,
      calculatedImpliedApr: (json['calculatedImpliedApr'] as num?)?.toDouble() ?? 0.0,
      startDate: startDate,
      dueDay: (json['dueDay'] as num?)?.toInt() ?? JalaliDate.fromDateTime(startDate).day,
      customEndDate: json['customEndDate'] != null ? DateTime.parse(json['customEndDate'] as String) : null,
      lenderName: json['lenderName'] as String?,
      accountId: json['accountId'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}

class LoanPortfolioSummary {
  final double totalPrincipal;
  final double totalLoanCost;
  final double totalPaid;
  final double totalRemaining;
  final int overdueCount;
  final double currentMonthDueTotal;
  final double currentMonthPaid;
  final double currentMonthRemaining;

  const LoanPortfolioSummary({
    required this.totalPrincipal,
    required this.totalLoanCost,
    required this.totalPaid,
    required this.totalRemaining,
    required this.overdueCount,
    required this.currentMonthDueTotal,
    required this.currentMonthPaid,
    required this.currentMonthRemaining,
  });

  double get overallProgress => totalLoanCost > 0 ? (totalPaid / totalLoanCost).clamp(0.0, 1.0) : 0.0;
  double get currentMonthProgress =>
      currentMonthDueTotal > 0 ? (currentMonthPaid / currentMonthDueTotal).clamp(0.0, 1.0) : 0.0;

  static LoanPortfolioSummary compute(
    List<LoanModel> loans, {
    DateTime? now,
    bool isJalali = true,
  }) {
    final ref = now ?? DateTime.now();
    final refJ = JalaliDate.fromDateTime(ref);

    double totalPrincipal = 0;
    double totalLoanCost = 0;
    double totalPaid = 0;
    double totalRemaining = 0;
    int overdueCount = 0;
    double currentMonthDueTotal = 0;
    double currentMonthPaid = 0;
    double currentMonthRemaining = 0;

    for (final loan in loans) {
      totalPrincipal += loan.principal;
      totalLoanCost += loan.totalLoanCost;
      totalPaid += loan.totalPaidSoFar;
      totalRemaining += loan.remainingDebt;
      if (loan.isOverdueAt(ref, isJalali)) overdueCount++;

      for (int idx = 0; idx < loan.totalInstallments; idx++) {
        final bool inCurrentMonth;
        if (isJalali) {
          final jDate = LoanModel.computeJalaliInstallmentDate(loan.startDate, idx, loan.dueDay);
          inCurrentMonth = jDate.year == refJ.year && jDate.month == refJ.month;
        } else {
          final gDate = LoanModel.computeGregorianInstallmentDate(loan.startDate, idx, loan.dueDay);
          inCurrentMonth = gDate.year == ref.year && gDate.month == ref.month;
        }
        if (inCurrentMonth) {
          currentMonthDueTotal += loan.installmentAmount;
          if (idx < loan.paidInstallments) {
            currentMonthPaid += loan.installmentAmount;
          } else {
            currentMonthRemaining += loan.installmentAmount;
          }
        }
      }
    }

    return LoanPortfolioSummary(
      totalPrincipal: totalPrincipal,
      totalLoanCost: totalLoanCost,
      totalPaid: totalPaid,
      totalRemaining: totalRemaining,
      overdueCount: overdueCount,
      currentMonthDueTotal: currentMonthDueTotal,
      currentMonthPaid: currentMonthPaid,
      currentMonthRemaining: currentMonthRemaining,
    );
  }
}
