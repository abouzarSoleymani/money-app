import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/export_utils.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/app_date_picker_dialog.dart';
import '../../widgets/chart_widgets.dart';
import '../../widgets/monthly_breakdown_sheet.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _selectedPeriodIndex = 0; // 0: This Month, 1: 3M, 2: 6M, 3: 12M, 4: Custom
  bool _isTableView = false;
  bool _shareIsIncome = false;
  DateTime? _customStart;
  DateTime? _customEnd;

  Future<void> _pickCustomRange(BuildContext context, bool isFa) async {
    final start = await showAppDatePicker(
      context: context,
      initialDate: _customStart ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (start == null || !context.mounted) return;
    final end = await showAppDatePicker(
      context: context,
      initialDate: _customEnd ?? DateTime.now(),
      firstDate: start,
      lastDate: DateTime(2035),
    );
    if (end == null) return;
    setState(() {
      _customStart = DateTime(start.year, start.month, start.day);
      _customEnd = DateTime(end.year, end.month, end.day, 23, 59, 59);
      _selectedPeriodIndex = 4;
    });
  }

  Future<void> _exportPdfReport({
    required BuildContext context,
    required bool isPersian,
    required String periodLabel,
    required double totalIncome,
    required double totalExpense,
    required double netSavings,
    required double savingsRate,
    required String currencyCode,
    required List<CategoryDonutData> donutData,
  }) async {
    try {
      final bytes = ExportUtils.generateSummaryPdf(
        title: 'HesabKetab Financial Summary',
        periodLabel: periodLabel,
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        netSavings: netSavings,
        savingsRate: savingsRate,
        currencyCode: currencyCode,
        topCategories: donutData.map((d) => MapEntry(d.label, d.amount)).toList(),
      );
      final fileName = 'hesabketab_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final savedUri = await FilePicker.saveFile(
        dialogTitle: isPersian ? 'ذخیره گزارش PDF' : 'Save PDF Report',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/pdf',
      );
      if (savedUri == null) {
        final tempDir = await getTemporaryDirectory();
        final tmp = File('${tempDir.path}/$fileName');
        await tmp.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles([XFile(tmp.path, mimeType: 'application/pdf', name: fileName)]);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isPersian ? 'گزارش PDF با موفقیت ذخیره شد.' : 'PDF report saved successfully.'),
            backgroundColor: AppColors.emerald,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isPersian ? 'خطا در خروجی PDF: $e' : 'PDF export error: $e'),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    }
  }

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
    String periodLabel;
    if (_selectedPeriodIndex == 0) {
      periodTxs = provider.currentMonthTransactions;
      periodLabel = 'This Month';
    } else if (_selectedPeriodIndex == 1) {
      final cutoff = now.subtract(const Duration(days: 90));
      periodTxs = provider.transactions.where((t) => t.date.isAfter(cutoff)).toList();
      periodLabel = 'Last 3 Months';
    } else if (_selectedPeriodIndex == 2) {
      final cutoff = now.subtract(const Duration(days: 180));
      periodTxs = provider.transactions.where((t) => t.date.isAfter(cutoff)).toList();
      periodLabel = 'Last 6 Months';
    } else if (_selectedPeriodIndex == 3) {
      final cutoff = now.subtract(const Duration(days: 365));
      periodTxs = provider.transactions.where((t) => t.date.isAfter(cutoff)).toList();
      periodLabel = 'Last 12 Months';
    } else {
      final s = _customStart ?? now.subtract(const Duration(days: 30));
      final e = _customEnd ?? now;
      periodTxs = provider.transactions.where((t) => !t.date.isBefore(s) && !t.date.isAfter(e)).toList();
      periodLabel = 'Custom Range';
    }

    final totalIncome = periodTxs
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (acc, t) => acc + t.amount);

    final totalExpense = periodTxs
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (acc, t) => acc + t.amount);

    final netSavings = totalIncome - totalExpense;
    final savingsRate = totalIncome > 0 ? ((netSavings / totalIncome) * 100).clamp(-100.0, 100.0) : 0.0;

    // Month-over-Month Expense Change (BR-003)
    final curJ = JalaliDate.now();
    final prevJ = curJ.addMonths(-1);
    final curMonthExp = provider.transactions
        .where((t) => t.type == TransactionType.expense && JalaliDate.fromDateTime(t.date).year == curJ.year && JalaliDate.fromDateTime(t.date).month == curJ.month)
        .fold(0.0, (s, t) => s + t.amount);
    final prevMonthExp = provider.transactions
        .where((t) => t.type == TransactionType.expense && JalaliDate.fromDateTime(t.date).year == prevJ.year && JalaliDate.fromDateTime(t.date).month == prevJ.month)
        .fold(0.0, (s, t) => s + t.amount);
    final double? momDeltaPct = prevMonthExp > 0 ? ((curMonthExp - prevMonthExp) / prevMonthExp) * 100 : null;

    // Category Share breakdown (Expense or Income)
    final shareType = _shareIsIncome ? TransactionType.income : TransactionType.expense;
    final shareTotal = _shareIsIncome ? totalIncome : totalExpense;
    Map<String, double> catAmounts = {};
    for (var t in periodTxs.where((t) => t.type == shareType)) {
      catAmounts[t.categoryId] = (catAmounts[t.categoryId] ?? 0.0) + t.amount;
    }

    List<CategoryDonutData> donutData = [];
    catAmounts.forEach((catId, amount) {
      final cat = provider.getCategoryById(catId);
      donutData.add(CategoryDonutData(
        label: cat?.name ?? l10n.miscCategory,
        amount: amount,
        color: Color(cat?.colorValue ?? (_shareIsIncome ? 0xFF3FBC99 : 0xFFFF7B51)),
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
              // Header + Export PDF & Chart/Table Toggle (RTE-003)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.financialReportsTitle,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton.outlined(
                        tooltip: isPersian ? (_isTableView ? 'نمایش نمودار' : 'نمایش جدول') : (_isTableView ? 'Chart View' : 'Table View'),
                        icon: Icon(_isTableView ? Icons.pie_chart_rounded : Icons.table_rows_rounded, size: 18),
                        onPressed: () => setState(() => _isTableView = !_isTableView),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton.icon(
                        onPressed: () => _exportPdfReport(
                          context: context,
                          isPersian: isPersian,
                          periodLabel: periodLabel,
                          totalIncome: totalIncome,
                          totalExpense: totalExpense,
                          netSavings: netSavings,
                          savingsRate: savingsRate,
                          currencyCode: provider.currency,
                          donutData: donutData,
                        ),
                        icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                        label: const Text('PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Period Selector (This Month, 3M, 6M, 12M, Custom)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildPeriodChip(l10n.periodThisMonth, 0, isDark),
                    const SizedBox(width: 8),
                    _buildPeriodChip(l10n.periodThreeMonths, 1, isDark),
                    const SizedBox(width: 8),
                    _buildPeriodChip(isPersian ? '۶ ماه' : '6 Months', 2, isDark),
                    const SizedBox(width: 8),
                    _buildPeriodChip(isPersian ? '۱۲ ماه' : '12 Months', 3, isDark),
                    const SizedBox(width: 8),
                    ActionChip(
                      label: Text(
                        isPersian ? 'بازه دلخواه' : 'Custom',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: _selectedPeriodIndex == 4 ? FontWeight.w700 : FontWeight.w500,
                          color: _selectedPeriodIndex == 4 ? AppColors.emerald : null,
                        ),
                      ),
                      avatar: Icon(
                        Icons.date_range_rounded,
                        size: 16,
                        color: _selectedPeriodIndex == 4 ? AppColors.emerald : null,
                      ),
                      side: BorderSide(
                        color: _selectedPeriodIndex == 4
                            ? AppColors.emerald
                            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      onPressed: () => _pickCustomRange(context, isPersian),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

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
                      onTap: () => showMonthlyBreakdownSheet(
                        context,
                        isExpense: false,
                        transactions: periodTxs,
                        periodTitle: isPersian ? 'جزئیات درآمد ($periodLabel)' : 'Income Details ($periodLabel)',
                      ),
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
                      onTap: () => showMonthlyBreakdownSheet(
                        context,
                        isExpense: true,
                        transactions: periodTxs,
                        periodTitle: isPersian ? 'جزئیات هزینه ($periodLabel)' : 'Expense Details ($periodLabel)',
                      ),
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
              // Month-over-Month Delta Card (BR-003)
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: momDeltaPct == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPersian ? 'تغییر هزینه نسبت به ماه قبل:' : 'Month-over-Month Expense:',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isPersian
                                ? 'برای مقایسه، ماه قبل باید هزینه داشته باشد'
                                : 'Needs previous month expense for comparison',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isPersian ? 'تغییر هزینه نسبت به ماه قبل:' : 'Month-over-Month Expense:',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${momDeltaPct >= 0 ? '+' : ''}${CurrencyFormatter.formatNumber(momDeltaPct, usePersianDigits: isPersian, decimalDigits: 1)}${isPersian ? '٪' : '%'}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: momDeltaPct <= 0 ? AppColors.emerald : AppColors.coral,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 20),

              if (!_isTableView) ...[
                // Dual Bar Chart
                DualBarChartWidget(
                  income: totalIncome,
                  expense: totalExpense,
                  currency: currency,
                ),
                const SizedBox(height: 20),
              ],

              // Category Share Card (Chart or Table + Expense/Income Toggle)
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _shareIsIncome
                                ? (isPersian ? 'سهم دسته‌های درآمد' : 'Income Category Share')
                                : l10n.categoryExpenseShareTitle,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(value: false, label: Text(l10n.expense, style: const TextStyle(fontSize: 11))),
                            ButtonSegment(value: true, label: Text(l10n.income, style: const TextStyle(fontSize: 11))),
                          ],
                          selected: {_shareIsIncome},
                          onSelectionChanged: (s) => setState(() => _shareIsIncome = s.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (_isTableView)
                      donutData.isEmpty
                          ? Text(isPersian ? 'این بازه تراکنشی ثبت نشده است' : 'No records in this period')
                          : Column(
                              children: donutData.map((d) {
                                final pct = shareTotal > 0 ? (d.amount / shareTotal) * 100 : 0.0;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    children: [
                                      Container(width: 10, height: 10, decoration: BoxDecoration(color: d.color, shape: BoxShape.circle)),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(d.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                                      Text(
                                        '${CurrencyFormatter.formatNumber(pct, usePersianDigits: isPersian, decimalDigits: 1)}${isPersian ? '٪' : '%'}',
                                        style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        CurrencyFormatter.formatAmount(d.amount, currency: currency, usePersianDigits: isPersian),
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            )
                    else
                      DonutChartWidget(
                        data: donutData,
                        totalAmount: shareTotal,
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

  Widget _buildPeriodChip(String label, int index, bool isDark) {
    final isSelected = _selectedPeriodIndex == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? AppColors.emerald
              : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.emerald.withOpacity(0.18),
      side: BorderSide(
        color: isSelected
            ? AppColors.emerald
            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      onSelected: (_) => setState(() => _selectedPeriodIndex = index),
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
    VoidCallback? onTap,
  }) {
    final card = Container(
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
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: card,
    );
  }
}