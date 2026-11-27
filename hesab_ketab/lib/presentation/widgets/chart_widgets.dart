import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/app_provider.dart';

class CategoryDonutData {
  final String label;
  final double amount;
  final Color color;

  CategoryDonutData({
    required this.label,
    required this.amount,
    required this.color,
  });
}

class DonutChartWidget extends StatelessWidget {
  final List<CategoryDonutData> data;
  final double totalAmount;
  final String currency;

  const DonutChartWidget({
    super.key,
    required this.data,
    required this.totalAmount,
    this.currency = 'تومان',
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (data.isEmpty || totalAmount <= 0) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        child: Text(
          l10n.noTransactionsInPeriod,
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            fontSize: 13,
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(180, 180),
                painter: _DonutChartPainter(data: data, total: totalAmount),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.totalExpenseChartLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatNumber(totalAmount, usePersianDigits: isPersian),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Breakdown List
        Column(
          children: data.map((item) {
            final percent = totalAmount > 0 ? (item.amount / totalAmount) * 100 : 0.0;
            final percentStr = isPersian
                ? '${CurrencyFormatter.toPersianDigits(percent.toStringAsFixed(1))}٪'
                : '${percent.toStringAsFixed(1)}%';

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    percentStr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    CurrencyFormatter.formatAmount(item.amount, currency: currency, usePersianDigits: isPersian),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<CategoryDonutData> data;
  final double total;

  _DonutChartPainter({required this.data, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0 || data.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    const strokeWidth = 24.0;

    double startAngle = -pi / 2;

    for (var item in data) {
      final sweepAngle = (item.amount / total) * 2 * pi;
      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      // Draw arc slightly indented for donut hole
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.total != total;
  }
}

class DualBarChartWidget extends StatelessWidget {
  final double income;
  final double expense;
  final String currency;

  const DualBarChartWidget({
    super.key,
    required this.income,
    required this.expense,
    this.currency = 'تومان',
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxVal = max(income, expense);
    final incomeRatio = maxVal > 0 ? (income / maxVal) : 0.0;
    final expenseRatio = maxVal > 0 ? (expense / maxVal) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.monthlyIncomeExpenseComparison,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 18),
          // Income Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.arrow_downward_rounded, color: AppColors.emerald, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        l10n.totalIncomeChartLabel,
                        style: const TextStyle(color: AppColors.emerald, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Text(
                    CurrencyFormatter.formatAmount(income, currency: currency, usePersianDigits: isPersian),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: incomeRatio,
                  backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightBorder,
                  valueColor: const AlwaysStoppedAnimation(AppColors.emerald),
                  minHeight: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Expense Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.arrow_upward_rounded, color: AppColors.coral, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        l10n.totalExpenseBarLabel,
                        style: const TextStyle(color: AppColors.coral, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Text(
                    CurrencyFormatter.formatAmount(expense, currency: currency, usePersianDigits: isPersian),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: expenseRatio,
                  backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightBorder,
                  valueColor: const AlwaysStoppedAnimation(AppColors.coral),
                  minHeight: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}