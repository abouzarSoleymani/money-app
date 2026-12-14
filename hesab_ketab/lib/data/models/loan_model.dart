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

  DateTime get endDate => computeGregorianInstallmentDate(startDate, _lastInstallmentOffset, dueDay);

  DateTime get nextDueDate => computeGregorianInstallmentDate(startDate, paidInstallments, dueDay);

  String get jalaliStartDate => JalaliDate.fromDateTime(startDate).formatShort();
  String get jalaliEndDate => computeJalaliInstallmentDate(startDate, _lastInstallmentOffset, dueDay).formatShort();
  String get jalaliNextDueDate => computeJalaliInstallmentDate(startDate, paidInstallments, dueDay).formatShort();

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
      'lenderName': lenderName,
      'accountId': accountId,
      'bookId': bookId,
    };
  }

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    return LoanModel(
      id: json['id'] as String,
      name: json['name'] as String,
      principal: (json['principal'] as num).toDouble(),
      totalInstallments: (json['totalInstallments'] as num).toInt(),
      paidInstallments: (json['paidInstallments'] as num?)?.toInt() ?? 0,
      installmentAmount: (json['installmentAmount'] as num).toDouble(),
      statedApr: (json['statedApr'] as num?)?.toDouble() ?? 0.0,
      calculatedImpliedApr: (json['calculatedImpliedApr'] as num?)?.toDouble() ?? 0.0,
      startDate: DateTime.parse(json['startDate'] as String),
      dueDay: (json['dueDay'] as num?)?.toInt() ?? 5,
      lenderName: json['lenderName'] as String?,
      accountId: json['accountId'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
