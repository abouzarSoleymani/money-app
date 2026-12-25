import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/planned_expense_model.dart';
import '../../../data/models/recurring_rule_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/app_date_picker_dialog.dart';

class RecurringRulesScreen extends StatelessWidget {
  final int initialTabIndex;
  const RecurringRulesScreen({super.key, this.initialTabIndex = 0});

  String _freqLabel(RecurrenceFrequency f, bool isFa) {
    switch (f) {
      case RecurrenceFrequency.daily:
        return isFa ? 'روزانه' : 'Daily';
      case RecurrenceFrequency.weekly:
        return isFa ? 'هفتگی' : 'Weekly';
      case RecurrenceFrequency.monthly:
        return isFa ? 'ماهانه' : 'Monthly';
      case RecurrenceFrequency.yearly:
        return isFa ? 'سالانه' : 'Yearly';
    }
  }

  void _showRuleDialog(BuildContext context, {RecurringRuleModel? existing}) {
    final provider = context.read<AppProvider>();
    final isFa = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? CurrencyFormatter.formatNumber(existing.amount, usePersianDigits: isFa) : '',
    );
    TransactionType selectedType = existing?.type ?? TransactionType.expense;
    RecurrenceFrequency selectedFreq = existing?.frequency ?? RecurrenceFrequency.monthly;
    int dayOfMonth = existing?.dayOfMonth ?? 1;
    String selectedAccountId = existing?.accountId ??
        (provider.accounts.isNotEmpty ? provider.accounts.first.id : '');
    final matchingCats = provider.categories.where((c) => c.isExpense == (selectedType != TransactionType.income)).toList();
    String selectedCategoryId = existing?.categoryId ??
        (matchingCats.isNotEmpty ? matchingCats.first.id : '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setDialogState) {
          final cats = provider.categories
              .where((c) => c.isExpense == (selectedType != TransactionType.income))
              .toList();
          if (cats.isNotEmpty && !cats.any((c) => c.id == selectedCategoryId)) {
            selectedCategoryId = cats.first.id;
          }

          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              existing == null
                  ? (isFa ? 'قبض / تراکنش دوره‌ای جدید' : 'New Recurring Rule')
                  : (isFa ? 'ویرایش تراکنش دوره‌ای' : 'Edit Recurring Rule'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<TransactionType>(
                    segments: [
                      ButtonSegment(
                        value: TransactionType.expense,
                        label: Text(isFa ? 'هزینه / قبض' : 'Expense'),
                      ),
                      ButtonSegment(
                        value: TransactionType.income,
                        label: Text(isFa ? 'درآمد دوره‌ای' : 'Income'),
                      ),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: (s) => setDialogState(() => selectedType = s.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: isFa ? 'عنوان (مثلاً اجاره، اینترنت، حقوق)' : 'Title (e.g. Rent, Internet)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: isFa ? 'مبلغ' : 'Amount',
                      suffixText: currency,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<RecurrenceFrequency>(
                    value: selectedFreq,
                    decoration: InputDecoration(labelText: isFa ? 'دوره تکرار' : 'Frequency'),
                    items: RecurrenceFrequency.values
                        .map((f) => DropdownMenuItem(value: f, child: Text(_freqLabel(f, isFa))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedFreq = v);
                    },
                  ),
                  if (selectedFreq == RecurrenceFrequency.monthly) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: dayOfMonth,
                      decoration: InputDecoration(labelText: isFa ? 'روز سررسید در ماه' : 'Day of Month'),
                      items: List.generate(31, (i) => i + 1)
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(CurrencyFormatter.formatDigits(d, usePersianDigits: isFa)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => dayOfMonth = v);
                      },
                    ),
                  ],
                  if (provider.accounts.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedAccountId,
                      decoration: InputDecoration(labelText: isFa ? 'حساب مرتبط' : 'Account'),
                      items: provider.accounts
                          .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedAccountId = v);
                      },
                    ),
                  ],
                  if (cats.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: InputDecoration(labelText: isFa ? 'دسته‌بندی' : 'Category'),
                      items: cats
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedCategoryId = v);
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(isFa ? 'انصراف' : 'Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
                onPressed: () async {
                  final title = titleCtrl.text.trim();
                  final amount = CurrencyFormatter.parseAmount(amountCtrl.text);
                  if (title.isEmpty || amount <= 0 || selectedAccountId.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isFa ? 'لطفاً عنوان و مبلغ معتبر وارد کنید.' : 'Enter valid title and amount.'),
                        backgroundColor: AppColors.coral,
                      ),
                    );
                    return;
                  }

                  if (existing == null) {
                    final rule = RecurringRuleModel(
                      id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      amount: amount,
                      type: selectedType,
                      frequency: selectedFreq,
                      dayOfMonth: selectedFreq == RecurrenceFrequency.monthly ? dayOfMonth : null,
                      accountId: selectedAccountId,
                      categoryId: selectedCategoryId,
                      lastTriggerDate: DateTime.now(),
                      isActive: true,
                      bookId: provider.activeBookId,
                    );
                    await provider.addRecurringRule(rule);
                  } else {
                    await provider.updateRecurringRule(
                      existing.copyWith(
                        title: title,
                        amount: amount,
                        type: selectedType,
                        frequency: selectedFreq,
                        dayOfMonth: selectedFreq == RecurrenceFrequency.monthly ? dayOfMonth : null,
                        accountId: selectedAccountId,
                        categoryId: selectedCategoryId,
                      ),
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(isFa ? 'ذخیره' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPlannedExpenseDialog(BuildContext context, {PlannedExpenseModel? existing}) {
    final provider = context.read<AppProvider>();
    final isFa = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? CurrencyFormatter.formatNumber(existing.amount, usePersianDigits: isFa) : '',
    );
    DateTime dueDate = existing?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    bool remindMe = existing?.remindMe ?? true;
    bool includeInMonthExpense = existing?.includeInMonthExpense ?? true;
    String selectedAccountId = existing?.accountId ??
        (provider.accounts.isNotEmpty ? provider.accounts.first.id : '');
    final expenseCats = provider.categories.where((c) => c.isExpense).toList();
    String selectedCategoryId = existing?.categoryId ??
        (expenseCats.isNotEmpty ? expenseCats.first.id : 'cat_other');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final dateLabel = provider.isJalaliCalendar
              ? CurrencyFormatter.formatDigits(JalaliDate.fromDateTime(dueDate).formatShort(), usePersianDigits: isFa)
              : CurrencyFormatter.formatDigits(
                  '${dueDate.year}/${dueDate.month.toString().padLeft(2, '0')}/${dueDate.day.toString().padLeft(2, '0')}',
                  usePersianDigits: isFa,
                );

          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              existing == null
                  ? (isFa ? 'خرید / هزینه آتی جدید' : 'New Planned Expense')
                  : (isFa ? 'ویرایش هزینه آتی' : 'Edit Planned Expense'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: isFa ? 'عنوان خرید یا هزینه' : 'Title',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: isFa ? 'مبلغ برآوردی' : 'Estimated Amount',
                      suffixText: currency,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showAppDatePicker(
                        context: dialogCtx,
                        initialDate: dueDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null && dialogCtx.mounted) {
                        setDialogState(() => dueDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(isFa ? 'تاریخ یادآوری / سررسید:' : 'Due Date:', style: const TextStyle(fontSize: 12)),
                          Text(dateLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.emerald)),
                        ],
                      ),
                    ),
                  ),
                  if (provider.accounts.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: provider.accounts.any((a) => a.id == selectedAccountId)
                          ? selectedAccountId
                          : provider.accounts.first.id,
                      decoration: InputDecoration(labelText: isFa ? 'حساب مرتبط' : 'Account'),
                      items: provider.accounts
                          .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedAccountId = v);
                      },
                    ),
                  ],
                  if (expenseCats.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: expenseCats.any((c) => c.id == selectedCategoryId)
                          ? selectedCategoryId
                          : expenseCats.first.id,
                      decoration: InputDecoration(labelText: isFa ? 'دسته‌بندی' : 'Category'),
                      items: expenseCats
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedCategoryId = v);
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.emerald,
                    title: Text(isFa ? 'یادآوری در سررسید' : 'Remind on due date', style: const TextStyle(fontSize: 13)),
                    value: remindMe,
                    onChanged: (v) => setDialogState(() => remindMe = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.violet,
                    title: Text(
                      isFa ? 'اضافه شدن به هزینه‌های آن ماه' : 'Include in monthly expenses',
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: includeInMonthExpense,
                    onChanged: (v) => setDialogState(() => includeInMonthExpense = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(isFa ? 'انصراف' : 'Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
                onPressed: () async {
                  final title = titleCtrl.text.trim();
                  final amount = CurrencyFormatter.parseAmount(amountCtrl.text);
                  if (title.isEmpty || amount <= 0) return;

                  if (existing == null) {
                    await provider.addPlannedExpense(
                      PlannedExpenseModel(
                        id: 'plan_${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        amount: amount,
                        dueDate: dueDate,
                        accountId: selectedAccountId,
                        categoryId: selectedCategoryId,
                        remindMe: remindMe,
                        includeInMonthExpense: includeInMonthExpense,
                        bookId: provider.activeBookId,
                      ),
                    );
                  } else {
                    await provider.updatePlannedExpense(
                      existing.copyWith(
                        title: title,
                        amount: amount,
                        dueDate: dueDate,
                        accountId: selectedAccountId,
                        categoryId: selectedCategoryId,
                        remindMe: remindMe,
                        includeInMonthExpense: includeInMonthExpense,
                      ),
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(isFa ? 'ذخیره' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isFa = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;
    final rules = provider.recurringRules;
    final planned = provider.plannedExpenses;

    return DefaultTabController(
      length: 2,
      initialIndex: initialTabIndex.clamp(0, 1),
      child: Builder(
        builder: (tabCtx) {
          return Scaffold(
            backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
            appBar: AppBar(
              title: Text(isFa ? 'برنامه‌ریزی و یادآورها' : 'Planning & Reminders'),
              bottom: TabBar(
                indicatorColor: AppColors.emerald,
                labelColor: AppColors.emerald,
                unselectedLabelColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                tabs: [
                  Tab(text: isFa ? 'خریدها و هزینه‌های آتی' : 'Planned Expenses'),
                  Tab(text: isFa ? 'قبوض دوره‌ای' : 'Recurring Bills'),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                final tabIdx = DefaultTabController.of(tabCtx).index;
                if (tabIdx == 0) {
                  _showPlannedExpenseDialog(context);
                } else {
                  _showRuleDialog(context);
                }
              },
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(isFa ? 'افزودن مورد' : 'Add Item'),
            ),
            body: TabBarView(
              children: [
                _buildPlannedExpensesTab(context, provider, planned, currency, isFa, isDark),
                _buildRecurringRulesTab(context, provider, rules, currency, isFa, isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlannedExpensesTab(
    BuildContext context,
    AppProvider provider,
    List<PlannedExpenseModel> items,
    String currency,
    bool isFa,
    bool isDark,
  ) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_note_rounded,
                size: 56,
                color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
              ),
              const SizedBox(height: 12),
              Text(
                isFa
                    ? 'هنوز خرید یا هزینه آتی برنامه‌ریزی نشده است.'
                    : 'No planned expenses yet.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final item = items[idx];
        final isOverdue = item.isOverdue();
        final dateStr = provider.isJalaliCalendar
            ? CurrencyFormatter.formatDigits(JalaliDate.fromDateTime(item.dueDate).formatShort(), usePersianDigits: isFa)
            : CurrencyFormatter.formatDigits(
                '${item.dueDate.year}/${item.dueDate.month.toString().padLeft(2, '0')}/${item.dueDate.day.toString().padLeft(2, '0')}',
                usePersianDigits: isFa,
              );

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isOverdue
                  ? AppColors.coral.withOpacity(0.6)
                  : (item.isCompleted ? AppColors.emerald.withOpacity(0.4) : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    item.isCompleted
                        ? Icons.check_circle_rounded
                        : (isOverdue ? Icons.notifications_active_rounded : Icons.schedule_rounded),
                    color: item.isCompleted
                        ? AppColors.emerald
                        : (isOverdue ? AppColors.coral : AppColors.violet),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        Text(
                          '$dateStr • ${item.includeInMonthExpense ? (isFa ? 'لحاظ در هزینه ماه' : 'Included in month') : (isFa ? 'فقط یادآور' : 'Reminder only')}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isOverdue
                                ? AppColors.coral
                                : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatAmount(item.amount, currency: currency, usePersianDigits: isFa),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.coral),
                  ),
                ],
              ),
              if (!item.isCompleted) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        await provider.completePlannedExpense(item.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isFa ? 'به عنوان هزینه واقعی ثبت شد.' : 'Recorded as actual expense.'),
                              backgroundColor: AppColors.emerald,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded, size: 17, color: AppColors.emerald),
                      label: Text(isFa ? 'ثبت خرید/هزینه' : 'Mark Paid', style: const TextStyle(fontSize: 12, color: AppColors.emerald)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => _showPlannedExpenseDialog(context, existing: item),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.coral),
                      onPressed: () => provider.deletePlannedExpense(item.id),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.coral),
                    onPressed: () => provider.deletePlannedExpense(item.id),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecurringRulesTab(
    BuildContext context,
    AppProvider provider,
    List<RecurringRuleModel> rules,
    String currency,
    bool isFa,
    bool isDark,
  ) {
    return rules.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_repeat_rounded,
                      size: 56,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isFa
                          ? 'هنوز قبض یا تراکنش تکرارشونده‌ای ثبت نشده است.'
                          : 'No recurring bills or transactions yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: rules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final rule = rules[idx];
                final accName = provider.getAccountById(rule.accountId)?.name ?? '';
                final isExpense = rule.type == TransactionType.expense;
                final lastDateStr = rule.lastTriggerDate == null
                    ? (isFa ? 'اجرا نشده' : 'Never')
                    : (provider.isJalaliCalendar
                        ? CurrencyFormatter.formatDigits(
                            JalaliDate.fromDateTime(rule.lastTriggerDate!).formatShort(),
                            usePersianDigits: isFa,
                          )
                        : CurrencyFormatter.formatDigits(
                            '${rule.lastTriggerDate!.year}/${rule.lastTriggerDate!.month.toString().padLeft(2, '0')}/${rule.lastTriggerDate!.day.toString().padLeft(2, '0')}',
                            usePersianDigits: isFa,
                          ));

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (isExpense ? AppColors.coral : AppColors.emerald).withOpacity(0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.repeat_rounded,
                              color: isExpense ? AppColors.coral : AppColors.emerald,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rule.title,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${_freqLabel(rule.frequency, isFa)} • $accName • ${isFa ? 'آخرین اجرا:' : 'Last:'} $lastDateStr',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: rule.isActive,
                            activeColor: AppColors.emerald,
                            onChanged: (_) => provider.toggleRecurringRule(rule.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            CurrencyFormatter.formatAmount(rule.amount, currency: currency, usePersianDigits: isFa),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isExpense ? AppColors.coral : AppColors.emerald,
                            ),
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () async {
                                  await provider.triggerRecurringRuleNow(rule.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(isFa ? 'تراکنش دوره با موفقیت ثبت شد.' : 'Recurring transaction recorded.'),
                                        backgroundColor: AppColors.emerald,
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                                label: Text(isFa ? 'ثبت الان' : 'Run Now', style: const TextStyle(fontSize: 12)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () => _showRuleDialog(context, existing: rule),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.coral),
                                onPressed: () => provider.deleteRecurringRule(rule.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
  }
}
