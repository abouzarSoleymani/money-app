import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/jalali_calendar_widget.dart';
import '../../widgets/bottom_sheets/new_transaction_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showCalendar = true;
  JalaliDate? _selectedDay;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const NewTransactionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isJalali = provider.isJalaliCalendar;
    final currency = provider.currencyName;
    final filteredTxs = provider.filteredTransactions;

    // Filter by selected day if chosen
    final displayTxs = _selectedDay == null
        ? filteredTxs
        : filteredTxs.where((t) {
            final tJ = JalaliDate.fromDateTime(t.date);
            return tJ.year == _selectedDay!.year &&
                tJ.month == _selectedDay!.month &&
                tJ.day == _selectedDay!.day;
          }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.transactionsAndCalendar,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _showCalendar = !_showCalendar),
                        icon: Icon(
                          _showCalendar ? Icons.view_list_rounded : Icons.calendar_month_rounded,
                          color: AppColors.emerald,
                        ),
                        tooltip: _showCalendar
                            ? l10n.continuousListView
                            : l10n.solarCalendarView,
                      ),
                      IconButton(
                        onPressed: () => _openAddSheet(context),
                        icon: const Icon(Icons.add_circle_rounded, color: AppColors.emerald, size: 28),
                        tooltip: l10n.newTransaction,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search Bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchPlaceholder,
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 22,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                ),
                onChanged: (val) => provider.setSearchQuery(val.trim()),
              ),
              const SizedBox(height: 12),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: l10n.all,
                      isSelected: provider.selectedTypeFilter == null,
                      onTap: () => provider.setTypeFilter(null),
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: l10n.allExpenses,
                      isSelected: provider.selectedTypeFilter == TransactionType.expense,
                      onTap: () => provider.setTypeFilter(TransactionType.expense),
                      activeColor: AppColors.coral,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: l10n.allIncomes,
                      isSelected: provider.selectedTypeFilter == TransactionType.income,
                      onTap: () => provider.setTypeFilter(TransactionType.income),
                      activeColor: AppColors.emerald,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: l10n.allTransfers,
                      isSelected: provider.selectedTypeFilter == TransactionType.transfer,
                      onTap: () => provider.setTypeFilter(TransactionType.transfer),
                      activeColor: AppColors.cyan,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Jalali Calendar View (Collapsible)
              if (_showCalendar) ...[
                JalaliCalendarWidget(
                  selectedMonth: provider.selectedCalendarMonth,
                  selectedDay: _selectedDay,
                  monthTransactions: provider.transactions,
                  onMonthChanged: (newMonth) {
                    provider.setCalendarMonth(newMonth);
                    setState(() => _selectedDay = null);
                  },
                  onDaySelected: (day) {
                    setState(() {
                      if (_selectedDay == day) {
                        _selectedDay = null; // Unselect day filter
                      } else {
                        _selectedDay = day;
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Selected Day Filter Banner
              if (_selectedDay != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.emerald.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.filter_alt_outlined, color: AppColors.emerald, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '${l10n.transactionsOfDay} ${_selectedDay!.formatFull()}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.emerald),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => setState(() => _selectedDay = null),
                        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.emerald),
                        tooltip: l10n.removeDayFilter,
                      ),
                    ],
                  ),
                ),

              // Monthly Summary Badge (RTE-002 ELM-008)
              Builder(
                builder: (_) {
                  final mIncome = filteredTxs
                      .where((t) => t.type == TransactionType.income)
                      .fold(0.0, (s, t) => s + t.amount);
                  final mExpense = filteredTxs
                      .where((t) => t.type == TransactionType.expense)
                      .fold(0.0, (s, t) => s + t.amount);
                  final mNet = mIncome - mExpense;
                  final currency = provider.currencyName;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.income, style: TextStyle(fontSize: 10, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                              Text(
                                '+${CurrencyFormatter.formatAmount(mIncome, currency: currency, usePersianDigits: isPersian)}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.emerald),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(l10n.expense, style: TextStyle(fontSize: 10, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                              Text(
                                '-${CurrencyFormatter.formatAmount(mExpense, currency: currency, usePersianDigits: isPersian)}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.coral),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(isPersian ? 'خالص ماه' : 'Month Net', style: TextStyle(fontSize: 10, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                              Text(
                                CurrencyFormatter.formatAmount(mNet, currency: currency, showSign: true, usePersianDigits: isPersian),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: mNet >= 0 ? AppColors.emerald : AppColors.coral,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // List Count Header
              Text(
                '${l10n.transactionsCount}: ${CurrencyFormatter.formatDigits(displayTxs.length, usePersianDigits: isPersian)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 10),

              // Transactions Items or Empty State
              if (displayTxs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 44,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.noTransactionsFound,
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => _openAddSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(l10n.newTransaction),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayTxs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final t = displayTxs[idx];
                    final cat = provider.getCategoryById(t.categoryId);
                    final acc = provider.getAccountById(t.accountId);
                    final isExpense = t.type == TransactionType.expense;
                    final isIncome = t.type == TransactionType.income;

                    // Formatted date based on Jalali vs Gregorian setting
                    final formattedDate = isJalali
                        ? (isPersian ? CurrencyFormatter.toPersianDigits(t.jalaliDate) : t.jalaliDate)
                        : '${t.date.year}/${t.date.month.toString().padLeft(2, '0')}/${t.date.day.toString().padLeft(2, '0')}';

                    return Dismissible(
                      key: Key(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsetsDirectional.only(end: 20),
                        decoration: BoxDecoration(
                          color: AppColors.coral,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete_rounded, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l10n.deleteTransaction),
                            content: Text(l10n.deleteTransactionConfirm),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral, foregroundColor: Colors.white),
                                child: Text(l10n.delete),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        provider.deleteTransaction(t.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.transactionDeletedSuccess)),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Color(cat?.colorValue ?? 0xFF3FBC99).withOpacity(0.16),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                cat != null ? IconHelper.getIcon(cat.iconCodePoint) : Icons.category_rounded,
                                color: Color(cat?.colorValue ?? 0xFF3FBC99),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.description ?? cat?.name ?? l10n.transactionItem,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Text(
                                        formattedDate,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                                        ),
                                      ),
                                      if (acc != null) ...[
                                        const SizedBox(width: 8),
                                        Text('•', style: TextStyle(color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight)),
                                        const SizedBox(width: 8),
                                        Text(
                                          acc.name,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${isExpense ? '-' : (isIncome ? '+' : '')}${CurrencyFormatter.formatAmount(t.amount, currency: currency, usePersianDigits: isPersian)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isExpense
                                    ? AppColors.coral
                                    : (isIncome ? AppColors.emerald : AppColors.cyan),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    Color activeColor = AppColors.emerald,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withOpacity(0.2)
              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? activeColor
                : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
          ),
        ),
      ),
    );
  }
}
