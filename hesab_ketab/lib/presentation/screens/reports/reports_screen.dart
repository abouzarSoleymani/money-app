import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/chart_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _selectedPeriodIndex = 0; // 0: This Month, 1: 3 Months, 2: This Year

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;
    final l10n = context.l10n;

    // Filter transactions based on period
    final now = DateTime.now();
    List<TransactionModel> periodTxs;
    if (_selectedPeriodIndex == 0) {
      // This Month
      periodTxs = provider.currentMonthTransactions;
    } else if (_selectedPeriodIndex == 1) {
      // Last 3 Months
      final cutoff = now.subtract(const Duration(days: 90));
      periodTxs = provider.transactions.where((t) => t.date.isAfter(cutoff)).toList();
    } else {
      // This Year
      final cutoff = now.subtract(const Duration(days: 365));
      periodTxs = provider.transactions.where((t) => t.date.isAfter(cutoff)).toList();
    }

    final totalIncome = periodTxs
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (acc, t) => acc + t.amount);

    final totalExpense = periodTxs
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (acc, t) => acc + t.amount);

    final netSavings = totalIncome - totalExpense;
    final savingsRate = totalIncome > 0 ? ((netSavings / totalIncome) * 100).clamp(-100.0, 100.0) : 0.0;

    // Category Expense breakdown for Donut Chart
    Map<String, double> catExpenses = {};
    for (var t in periodTxs.where((t) => t.type == TransactionType.expense)) {
      catExpenses[t.categoryId] = (catExpenses[t.categoryId] ?? 0.0) + t.amount;
    }

    List<CategoryDonutData> donutData = [];
    catExpenses.forEach((catId, amount) {
      final cat = provider.getCategoryById(catId);
      donutData.add(CategoryDonutData(
        label: cat?.name ?? l10n.miscCategory,
        amount: amount,
        color: Color(cat?.colorValue ?? 0xFFFF7B51),
      ));
    });
    donutData.sort((a, b) => b.amount.compareTo(a.amount));

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                l10n.financialReportsTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 14),

              // Period Selector
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: Row(
                  children: [
                    _buildPeriodTab(l10n.periodThisMonth, 0, isDark),
                    _buildPeriodTab(l10n.periodThreeMonths, 1, isDark),
                    _buildPeriodTab(l10n.periodThisYear, 2, isDark),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4 KPI Summary Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      title: l10n.totalIncomeStat,
                      amount: totalIncome,
                      currency: currency,
                      icon: Icons.trending_up_rounded,
                      color: AppColors.emerald,
                      isDark: isDark,
                      isPersian: isPersian,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildKpiCard(
                      title: l10n.totalExpenseStat,
                      amount: totalExpense,
                      currency: currency,
                      icon: Icons.trending_down_rounded,
                      color: AppColors.coral,
                      isDark: isDark,
                      isPersian: isPersian,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      title: l10n.netSavingsStat,
                      amount: netSavings,
                      currency: currency,
                      icon: Icons.savings_rounded,
                      color: netSavings >= 0 ? AppColors.emerald : AppColors.coral,
                      isDark: isDark,
                      isPersian: isPersian,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 14, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.pie_chart_rounded, color: AppColors.gold, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.savingsRateStat,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${CurrencyFormatter.formatNumber(savingsRate, usePersianDigits: isPersian, decimalDigits: 1)}%',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: savingsRate >= 0 ? AppColors.gold : AppColors.coral,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Dual Bar Chart
              DualBarChartWidget(
                income: totalIncome,
                expense: totalExpense,
                currency: currency,
              ),
              const SizedBox(height: 20),

              // Category Expense Donut Chart Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.categoryExpenseShareTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 18),
                    DonutChartWidget(
                      data: donutData,
                      totalAmount: totalExpense,
                      currency: currency,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodTab(String label, int index, bool isDark) {
    final isSelected = _selectedPeriodIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriodIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.emerald.withOpacity(0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? Border.all(color: AppColors.emerald, width: 1.5) : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AppColors.emerald
                  : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required double amount,
    required String currency,
    required IconData icon,
    required Color color,
    required bool isDark,
    required bool isPersian,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            CurrencyFormatter.formatAmount(amount, currency: currency, usePersianDigits: isPersian),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}