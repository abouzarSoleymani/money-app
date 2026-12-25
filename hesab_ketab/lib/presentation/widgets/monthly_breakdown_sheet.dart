import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/icon_helper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/loan_model.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../screens/loans/loans_screen.dart';

class CategoryBreakdownEntry {
  final String categoryId;
  final String categoryName;
  final int iconCodePoint;
  final Color color;
  final double amount;
  final int count;

  const CategoryBreakdownEntry({
    required this.categoryId,
    required this.categoryName,
    required this.iconCodePoint,
    required this.color,
    required this.amount,
    required this.count,
  });
}

class MonthlyFlowBreakdown {
  final double total;
  final double regularTotal;
  final double loanInstallmentsTotal;
  final double recurringTotal;
  final List<CategoryBreakdownEntry> categories;

  const MonthlyFlowBreakdown({
    required this.total,
    required this.regularTotal,
    required this.loanInstallmentsTotal,
    required this.recurringTotal,
    required this.categories,
  });

  static MonthlyFlowBreakdown compute({
    required List<TransactionModel> transactions,
    required List<CategoryModel> categories,
    required bool isExpense,
    required bool isPersian,
  }) {
    final targetType = isExpense ? TransactionType.expense : TransactionType.income;
    final filtered = transactions.where((t) => t.type == targetType).toList();

    double total = 0;
    double regularTotal = 0;
    double loanTotal = 0;
    double recurringTotal = 0;

    final Map<String, double> catSums = {};
    final Map<String, int> catCounts = {};

    for (final tx in filtered) {
      total += tx.amount;
      if (tx.categoryId == 'cat_loan' || tx.categoryId.startsWith('cat_loan_')) {
        loanTotal += tx.amount;
      } else if (tx.isRecurring) {
        recurringTotal += tx.amount;
      } else {
        regularTotal += tx.amount;
      }
      catSums[tx.categoryId] = (catSums[tx.categoryId] ?? 0) + tx.amount;
      catCounts[tx.categoryId] = (catCounts[tx.categoryId] ?? 0) + 1;
    }

    final List<CategoryBreakdownEntry> entries = catSums.entries.map((e) {
      final cat = categories.cast<CategoryModel?>().firstWhere(
            (c) => c?.id == e.key,
            orElse: () => null,
          );
      return CategoryBreakdownEntry(
        categoryId: e.key,
        categoryName: cat?.name ?? (isPersian ? 'سایر' : 'Other'),
        iconCodePoint: cat?.iconCodePoint ?? Icons.category_rounded.codePoint,
        color: cat != null ? Color(cat.colorValue) : (isExpense ? AppColors.coral : AppColors.emerald),
        amount: e.value,
        count: catCounts[e.key] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return MonthlyFlowBreakdown(
      total: total,
      regularTotal: regularTotal,
      loanInstallmentsTotal: loanTotal,
      recurringTotal: recurringTotal,
      categories: entries,
    );
  }
}

Future<void> showMonthlyBreakdownSheet(
  BuildContext context, {
  required bool isExpense,
  required List<TransactionModel> transactions,
  String? periodTitle,
  bool includePlannedExpenses = false,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _MonthlyBreakdownSheetBody(
      isExpense: isExpense,
      transactions: transactions,
      periodTitle: periodTitle,
      includePlannedExpenses: includePlannedExpenses,
    ),
  );
}

class _MonthlyBreakdownSheetBody extends StatelessWidget {
  final bool isExpense;
  final List<TransactionModel> transactions;
  final String? periodTitle;
  final bool includePlannedExpenses;

  const _MonthlyBreakdownSheetBody({
    required this.isExpense,
    required this.transactions,
    this.periodTitle,
    this.includePlannedExpenses = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;

    final breakdown = MonthlyFlowBreakdown.compute(
      transactions: transactions,
      categories: provider.categories,
      isExpense: isExpense,
      isPersian: isPersian,
    );

    final loanSummary = isExpense
        ? LoanPortfolioSummary.compute(provider.loans, isJalali: provider.isJalaliCalendar)
        : null;

    final accentColor = isExpense ? AppColors.coral : AppColors.emerald;
    final plannedAdded = (isExpense && includePlannedExpenses) ? provider.currentMonthPlannedExpenseTotal : 0.0;
    final headerTotal = breakdown.total + plannedAdded;
    final heading = periodTitle ??
        (isExpense
            ? (isPersian ? 'جزئیات هزینه‌های این ماه' : 'This Month Expense Breakdown')
            : (isPersian ? 'جزئیات درآمدهای این ماه' : 'This Month Income Breakdown'));

    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      maxChildSize: 0.92,
      minChildSize: 0.45,
      expand: false,
      builder: (_, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      heading,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatAmount(headerTotal, currency: currency, usePersianDigits: isPersian),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: accentColor),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    if (isExpense) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _bucketTile(
                              label: isPersian ? 'خرید و عادی' : 'Purchases',
                              amount: breakdown.regularTotal,
                              currency: currency,
                              isPersian: isPersian,
                              color: AppColors.coral,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _bucketTile(
                              label: isPersian ? 'اقساط وام' : 'Loan Paid',
                              amount: breakdown.loanInstallmentsTotal,
                              currency: currency,
                              isPersian: isPersian,
                              color: AppColors.violet,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _bucketTile(
                              label: isPersian ? 'دوره‌ای' : 'Recurring',
                              amount: breakdown.recurringTotal,
                              currency: currency,
                              isPersian: isPersian,
                              color: AppColors.gold,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (provider.currentMonthPlannedExpenseTotal > 0)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isPersian ? 'خریدها و هزینه‌های آتی لحاظ‌شده در این ماه:' : 'Included Planned Expenses:',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                CurrencyFormatter.formatAmount(
                                  provider.currentMonthPlannedExpenseTotal,
                                  currency: currency,
                                  usePersianDigits: isPersian,
                                ),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.gold),
                              ),
                            ],
                          ),
                        ),
                      if (loanSummary != null && provider.loans.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: AppColors.violet.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.violet.withOpacity(0.25)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.account_balance_rounded, color: AppColors.violet, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isPersian ? 'اقساط وام این ماه' : 'This Month Loans',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isPersian
                                          ? 'پرداخت‌شده: ${CurrencyFormatter.formatAmount(loanSummary.currentMonthPaid, currency: currency, usePersianDigits: true)} • مانده: ${CurrencyFormatter.formatAmount(loanSummary.currentMonthRemaining, currency: currency, usePersianDigits: true)}'
                                          : 'Paid: ${CurrencyFormatter.formatAmount(loanSummary.currentMonthPaid, currency: currency, usePersianDigits: false)} • Left: ${CurrencyFormatter.formatAmount(loanSummary.currentMonthRemaining, currency: currency, usePersianDigits: false)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const LoansScreen()),
                                  );
                                },
                                child: Text(isPersian ? 'وام‌ها' : 'Loans', style: const TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        ),
                    ],
                    Text(
                      isPersian ? 'تفکیک بر اساس دسته‌بندی' : 'Breakdown by Category',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (breakdown.categories.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            isPersian ? 'تراکنشی در این بازه ثبت نشده است.' : 'No transactions in this period.',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                            ),
                          ),
                        ),
                      )
                    else
                      ...breakdown.categories.map((entry) {
                        final ratio = breakdown.total > 0 ? (entry.amount / breakdown.total).clamp(0.0, 1.0) : 0.0;
                        final pctStr = CurrencyFormatter.formatNumber(ratio * 100, usePersianDigits: isPersian, decimalDigits: 1);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: entry.color.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      IconHelper.getIcon(entry.iconCodePoint),
                                      size: 16,
                                      color: entry.color,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${entry.categoryName} (${CurrencyFormatter.formatDigits(entry.count, usePersianDigits: isPersian)})',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Text(
                                    '${CurrencyFormatter.formatAmount(entry.amount, currency: currency, usePersianDigits: isPersian)} ($pctStr٪)',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: entry.color),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                  valueColor: AlwaysStoppedAnimation(entry.color),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bucketTile({
    required String label,
    required double amount,
    required String currency,
    required bool isPersian,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.formatAmount(amount, currency: currency, usePersianDigits: isPersian),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

