import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/jalali_engine.dart';
import '../../core/localization/l10n.dart';
import '../../providers/app_provider.dart';

/// Opens an appropriate Date Picker based on the active calendar preference:
/// - If Jalali (Solar Hijri) calendar is active: displays [AppJalaliDatePickerDialog].
/// - If Gregorian calendar is active: displays Flutter's native [showDatePicker].
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final provider = context.read<AppProvider>();
  final isJalali = provider.isJalaliCalendar;

  if (isJalali) {
    return showDialog<DateTime>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AppJalaliDatePickerDialog(
        initialDate: initialDate,
        firstDate: firstDate ?? DateTime(2015),
        lastDate: lastDate ?? DateTime(2035),
      ),
    );
  } else {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(2015),
      lastDate: lastDate ?? DateTime(2035),
    );
  }
}

/// A specialized, elegant Solar Hijri (Jalali) Date Picker Dialog.
class AppJalaliDatePickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const AppJalaliDatePickerDialog({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<AppJalaliDatePickerDialog> createState() => _AppJalaliDatePickerDialogState();
}

class _AppJalaliDatePickerDialogState extends State<AppJalaliDatePickerDialog> {
  late JalaliDate _selectedDate;
  late JalaliDate _displayedMonth;
  bool _isSelectingYearMonth = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = JalaliDate.fromDateTime(widget.initialDate);
    _displayedMonth = JalaliDate(_selectedDate.year, _selectedDate.month, 1);
  }

  void _onMonthChanged(int delta) {
    setState(() {
      _displayedMonth = _displayedMonth.addMonths(delta);
    });
  }

  void _selectToday() {
    final nowJ = JalaliDate.now();
    setState(() {
      _selectedDate = nowJ;
      _displayedMonth = JalaliDate(nowJ.year, nowJ.month, 1);
      _isSelectingYearMonth = false;
    });
  }

  void _confirm() {
    Navigator.of(context).pop(_selectedDate.toDateTime());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPersian = context.read<AppProvider>().isPersian;
    final l10n = context.l10n;
    final today = JalaliDate.now();

    final weekdayTitles = isPersian
        ? JalaliDate.weekDayShortNames
        : const ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      elevation: 12,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Selected Date Display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : AppColors.emerald.withOpacity(0.08),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPersian ? 'انتخاب تاریخ' : 'Select Date',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isPersian
                            ? CurrencyFormatter.toPersianDigits(_selectedDate.formatFull())
                            : _selectedDate.formatFull(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.emerald : AppColors.emeraldDark,
                        ),
                      ),
                      IconButton(
                        onPressed: _selectToday,
                        tooltip: isPersian ? 'امروز' : 'Today',
                        icon: const Icon(Icons.today_rounded, color: AppColors.emerald),
                        iconSize: 22,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Month & Year Navigator / Mode Toggle
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _onMonthChanged(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                      tooltip: l10n.prevMonth,
                      visualDensity: VisualDensity.compact,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                    Flexible(
                      child: InkWell(
                        onTap: () => setState(() => _isSelectingYearMonth = !_isSelectingYearMonth),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  '${_displayedMonth.monthName} ${CurrencyFormatter.formatDigits(_displayedMonth.year, usePersianDigits: isPersian)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                _isSelectingYearMonth ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
                                color: AppColors.emerald,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _onMonthChanged(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                      tooltip: l10n.nextMonth,
                      visualDensity: VisualDensity.compact,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ],
                ),
              ),
            ),

            // Content Area: Month/Year Grid OR Days Calendar Grid
            if (_isSelectingYearMonth)
              _buildYearMonthPicker(isDark, isPersian)
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Weekday headers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: weekdayTitles.map((title) {
                        final isWeekend = isPersian ? (title == 'ج') : (title == 'Fr');
                        return Expanded(
                          child: Center(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isWeekend
                                    ? AppColors.coral
                                    : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),

                    // Days Grid
                    _buildDaysGrid(isDark, isPersian, today),
                  ],
                ),
              ),

            const SizedBox(height: 12),
            const Divider(height: 1),

            // Actions: Cancel / Confirm
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    child: Text(
                      l10n.cancel,
                      style: TextStyle(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      elevation: 0,
                    ),
                    child: Text(
                      l10n.confirm,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaysGrid(bool isDark, bool isPersian, JalaliDate today) {
    final int daysInMonth = _displayedMonth.monthDays;
    final JalaliDate firstDay = JalaliDate(_displayedMonth.year, _displayedMonth.month, 1);
    final int startWeekday = firstDay.weekDay; // 0 = Shanbeh ... 6 = Jomeh
    final int totalCells = startWeekday + daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemBuilder: (ctx, index) {
        if (index < startWeekday) {
          return const SizedBox.shrink();
        }

        final int dayNum = index - startWeekday + 1;
        final isSelected = _selectedDate.year == _displayedMonth.year &&
            _selectedDate.month == _displayedMonth.month &&
            _selectedDate.day == dayNum;

        final isCurrentDay = today.year == _displayedMonth.year &&
            today.month == _displayedMonth.month &&
            today.day == dayNum;

        final cellDate = JalaliDate(_displayedMonth.year, _displayedMonth.month, dayNum);
        final isWeekend = (cellDate.weekDay == 6); // Jomeh

        return InkWell(
          onTap: () {
            setState(() {
              _selectedDate = cellDate;
            });
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.emerald
                  : (isCurrentDay ? AppColors.emerald.withOpacity(0.15) : Colors.transparent),
              shape: BoxShape.circle,
              border: isCurrentDay && !isSelected
                  ? Border.all(color: AppColors.emerald, width: 1.5)
                  : null,
            ),
            child: Center(
              child: Text(
                CurrencyFormatter.formatDigits(dayNum, usePersianDigits: isPersian),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : (isCurrentDay ? FontWeight.w700 : FontWeight.w500),
                  color: isSelected
                      ? Colors.white
                      : (isWeekend
                          ? AppColors.coral
                          : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildYearMonthPicker(bool isDark, bool isPersian) {
    return Container(
      height: 230,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Year Selector
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 40,
              itemBuilder: (ctx, i) {
                final year = 1390 + i;
                final isCur = _displayedMonth.year == year;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(CurrencyFormatter.formatDigits(year, usePersianDigits: isPersian)),
                    selected: isCur,
                    selectedColor: AppColors.emerald,
                    labelStyle: TextStyle(
                      color: isCur ? Colors.white : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                      fontSize: 12,
                      fontWeight: isCur ? FontWeight.w700 : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          final maxDay = JalaliDate.daysInMonth(year, _displayedMonth.month);
                          final clampedDay = _selectedDate.day > maxDay ? maxDay : _selectedDate.day;
                          _displayedMonth = JalaliDate(year, _displayedMonth.month, 1);
                          _selectedDate = JalaliDate(year, _displayedMonth.month, clampedDay);
                        });
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Month Grid (12 months)
          Expanded(
            child: GridView.builder(
              itemCount: 12,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.2,
              ),
              itemBuilder: (ctx, idx) {
                final monthIdx = idx + 1;
                final isCur = _displayedMonth.month == monthIdx;
                final monthName = JalaliDate.monthNames[idx];
                return InkWell(
                  onTap: () {
                    setState(() {
                      final maxDay = JalaliDate.daysInMonth(_displayedMonth.year, monthIdx);
                      final clampedDay = _selectedDate.day > maxDay ? maxDay : _selectedDate.day;
                      _displayedMonth = JalaliDate(_displayedMonth.year, monthIdx, 1);
                      _selectedDate = JalaliDate(_displayedMonth.year, monthIdx, clampedDay);
                      _isSelectingYearMonth = false;
                    });
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCur
                          ? AppColors.emerald
                          : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isCur ? AppColors.emerald : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        monthName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isCur ? FontWeight.w700 : FontWeight.w500,
                          color: isCur
                              ? Colors.white
                              : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
