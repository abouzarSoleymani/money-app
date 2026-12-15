import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/jalali_engine.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/app_provider.dart';

class JalaliCalendarWidget extends StatelessWidget {
  final JalaliDate selectedMonth;
  final JalaliDate? selectedDay;
  final List<TransactionModel> monthTransactions;
  final Function(JalaliDate newMonth) onMonthChanged;
  final Function(JalaliDate day) onDaySelected;

  const JalaliCalendarWidget({
    super.key,
    required this.selectedMonth,
    this.selectedDay,
    required this.monthTransactions,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isJalali = provider.isJalaliCalendar;

    final int daysInCurrentMonth = selectedMonth.monthDays;
    final JalaliDate firstDayOfMonth = JalaliDate(selectedMonth.year, selectedMonth.month, 1);
    final int startWeekday = firstDayOfMonth.weekDay; // 0 = Shanbeh ... 6 = Jomeh
    final JalaliDate today = JalaliDate.now();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<String> weekdayTitles = isPersian
        ? JalaliDate.weekDayShortNames
        : const ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];

    // Header Month/Year display
    final String headerMonthYear = isJalali
        ? '${selectedMonth.monthName} ${CurrencyFormatter.formatDigits(selectedMonth.year, usePersianDigits: isPersian)}'
        : () {
            final dt = selectedMonth.toDateTime();
            final monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
            return '${monthsEn[dt.month - 1]} ${CurrencyFormatter.formatDigits(dt.year, usePersianDigits: isPersian)}';
          }();

    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month Selector Header
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => onMonthChanged(selectedMonth.addMonths(-1)),
                  icon: const Icon(Icons.chevron_left_rounded, color: AppColors.emerald),
                  tooltip: l10n.prevMonth,
                ),
                Text(
                  headerMonthYear,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                IconButton(
                  onPressed: () => onMonthChanged(selectedMonth.addMonths(1)),
                  icon: const Icon(Icons.chevron_right_rounded, color: AppColors.emerald),
                  tooltip: l10n.nextMonth,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Weekday Titles
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdayTitles.map((dayName) {
              final isWeekend = isPersian ? (dayName == 'ج') : (dayName == 'Fr');
              return Expanded(
                child: Center(
                  child: Text(
                    dayName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isWeekend
                          ? AppColors.coral
                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          const SizedBox(height: 10),

          // Day Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.0,
            ),
            itemCount: startWeekday + daysInCurrentMonth,
            itemBuilder: (context, index) {
              if (index < startWeekday) {
                return const SizedBox.shrink(); // Empty slot before first day
              }

              final dayNumber = index - startWeekday + 1;
              final currentCellDate = JalaliDate(selectedMonth.year, selectedMonth.month, dayNumber);
              final isToday = currentCellDate == today;
              final isSelected = selectedDay != null && currentCellDate == selectedDay;
              final isFriday = currentCellDate.weekDay == 6;

              // Check if there are transactions on this day
              final dayTxs = monthTransactions.where((t) {
                final tJ = JalaliDate.fromDateTime(t.date);
                return tJ.year == currentCellDate.year &&
                    tJ.month == currentCellDate.month &&
                    tJ.day == currentCellDate.day;
              }).toList();

              final hasIncome = dayTxs.any((t) => t.type == TransactionType.income);
              final hasExpense = dayTxs.any((t) => t.type == TransactionType.expense);

              return InkWell(
                onTap: () => onDaySelected(currentCellDate),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.emerald
                        : (isToday ? AppColors.emerald.withOpacity(0.15) : Colors.transparent),
                    borderRadius: BorderRadius.circular(12),
                    border: isToday && !isSelected
                        ? Border.all(color: AppColors.emerald, width: 1.5)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        CurrencyFormatter.formatDigits(dayNumber, usePersianDigits: isPersian),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: (isSelected || isToday) ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : (isFriday
                                  ? AppColors.coral
                                  : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                        ),
                      ),
                      if (MediaQuery.of(context).size.width >= 600 && (hasExpense || hasIncome)) ...[
                        const SizedBox(height: 2),
                        if (hasExpense)
                          Text(
                            '-${CurrencyFormatter.formatNumber(dayTxs.where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount), usePersianDigits: isPersian)}',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.coral,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (hasIncome)
                          Text(
                            '+${CurrencyFormatter.formatNumber(dayTxs.where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount), usePersianDigits: isPersian)}',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.emerald,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ] else ...[
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (hasExpense)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : AppColors.coral,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if (hasIncome)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : AppColors.emerald,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
