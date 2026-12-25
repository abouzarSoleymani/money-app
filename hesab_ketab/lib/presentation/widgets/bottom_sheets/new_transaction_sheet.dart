import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/default_categories.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/recurring_rule_model.dart';
import '../../../data/models/credit_wallet_model.dart';
import '../../../providers/app_provider.dart';
import 'new_account_sheet.dart';
import '../app_date_picker_dialog.dart';

class NewTransactionSheet extends StatefulWidget {
  final TransactionType initialType;

  const NewTransactionSheet({
    super.key,
    this.initialType = TransactionType.expense,
  });

  @override
  State<NewTransactionSheet> createState() => _NewTransactionSheetState();
}

class _NewTransactionSheetState extends State<NewTransactionSheet> {
  late TransactionType _selectedType;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String? _selectedAccountId;
  String? _selectedTargetAccountId;
  String? _selectedCategoryId;
  String? _selectedPersonId;
  bool _isRecurringMonthly = false;
  late JalaliDate _selectedDate;
  bool _payWithCreditWallet = false;
  String? _selectedCreditWalletId;
  int _creditInstallmentsCount = 4;
  bool _payFirstCreditInstallmentNow = true;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _selectedDate = JalaliDate.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AppProvider>();
      if (provider.accounts.isNotEmpty) {
        setState(() {
          _selectedAccountId = provider.accounts.first.id;
          if (provider.accounts.length > 1) {
            _selectedTargetAccountId = provider.accounts[1].id;
          }
        });
      }
      final relevantCats = provider.categories
          .where((c) => c.isExpense == (_selectedType == TransactionType.expense))
          .toList();
      if (relevantCats.isNotEmpty) {
        setState(() {
          _selectedCategoryId = relevantCats.first.id;
        });
      }
      if (provider.people.isNotEmpty) {
        setState(() {
          _selectedPersonId = provider.people.first.id;
        });
      }
      if (provider.creditWallets.isNotEmpty) {
        setState(() {
          _selectedCreditWalletId = provider.creditWallets.first.id;
          _creditInstallmentsCount = provider.creditWallets.first.brand.defaultInstallmentsCount;
          _payFirstCreditInstallmentNow = _creditInstallmentsCount > 1;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType type) {
    setState(() {
      _selectedType = type;
      final provider = context.read<AppProvider>();
      final isExp = type == TransactionType.expense;
      final relevantCats = provider.categories.where((c) => c.isExpense == isExp).toList();
      if (relevantCats.isNotEmpty) {
        _selectedCategoryId = relevantCats.first.id;
      }
    });
  }

  void _pickJalaliDate(BuildContext context) {
    final l10n = context.l10n;
    final nowJ = JalaliDate.now();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.transactionDateTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.today_rounded, color: AppColors.emerald),
                  title: Text(l10n.todayLabel),
                  subtitle: Text(nowJ.formatFull()),
                  onTap: () {
                    setState(() => _selectedDate = nowJ);
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.history_rounded, color: AppColors.cyan),
                  title: Text(l10n.yesterdayLabel),
                  subtitle: Text(
                    JalaliDate.fromDateTime(DateTime.now().subtract(const Duration(days: 1)))
                        .formatFull(),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedDate = JalaliDate.fromDateTime(
                        DateTime.now().subtract(const Duration(days: 1)),
                      );
                    });
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_month_rounded, color: AppColors.violet),
                  title: Text(l10n.selectFromCalendar),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final picked = await showAppDatePicker(
                      context: context,
                      initialDate: _selectedDate.toDateTime(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedDate = JalaliDate.fromDateTime(picked);
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveTransaction() {
    final l10n = context.l10n;
    final amount = CurrencyFormatter.parseAmount(_amountController.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.validAmountPrompt)),
      );
      return;
    }

    final provider = context.read<AppProvider>();
    if (_selectedType == TransactionType.expense && _payWithCreditWallet && _selectedCreditWalletId != null) {
      final wallet = provider.creditWallets.firstWhere(
        (w) => w.id == _selectedCreditWalletId,
        orElse: () => provider.creditWallets.first,
      );
      final hasUpfrontFirst = _creditInstallmentsCount > 1 &&
          _payFirstCreditInstallmentNow &&
          _selectedAccountId != null &&
          _selectedAccountId!.isNotEmpty;
      final perInstallment = amount / _creditInstallmentsCount;
      final creditDebtAdded = hasUpfrontFirst ? (amount - perInstallment) : amount;
      if (creditDebtAdded > wallet.availableCredit) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.isPersian
                  ? 'مبلغ تعهد بیشتر از اعتبار آزاد (${CurrencyFormatter.formatAmount(wallet.availableCredit, currency: provider.currencyName, usePersianDigits: true)}) است'
                  : 'Purchase exceeds available credit',
            ),
          ),
        );
        return;
      }

      final desc = _descController.text.trim();
      provider.recordCreditPurchase(
        walletId: wallet.id,
        title: desc.isNotEmpty ? desc : (provider.isPersian ? 'خرید اعتباری' : 'Credit Purchase'),
        totalAmount: amount,
        installmentsCount: _creditInstallmentsCount,
        categoryId: _selectedCategoryId ?? 'cat_other_exp',
        firstInstallmentBankAccountId: hasUpfrontFirst ? _selectedAccountId : null,
        date: _selectedDate.toDateTime(),
      );
      Navigator.of(context).pop();
      return;
    }

    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.selectAccountPrompt)),
      );
      return;
    }

    if (_selectedType == TransactionType.transfer) {
      if (_selectedTargetAccountId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.selectDestAccountPrompt)),
        );
        return;
      }
      if (_selectedAccountId == _selectedTargetAccountId) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.sameAccountError)),
        );
        return;
      }
    }

    final newTx = TransactionModel(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      bookId: provider.activeBookId,
      type: _selectedType,
      amount: amount,
      categoryId: _selectedCategoryId ?? 'cat_other_exp',
      accountId: _selectedAccountId!,
      targetAccountId: _selectedType == TransactionType.transfer ? _selectedTargetAccountId : null,
      personId: _selectedType == TransactionType.debtRepayment ? _selectedPersonId : null,
      date: _selectedDate.toDateTime(),
      jalaliDate: _selectedDate.formatShort(),
      description: _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
    );

    provider.addTransaction(newTx);
    if (_isRecurringMonthly && (_selectedType == TransactionType.expense || _selectedType == TransactionType.income)) {
      provider.addRecurringRule(
        RecurringRuleModel(
          id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
          title: newTx.description ?? (_selectedType == TransactionType.expense ? 'قبض / هزینه ماهانه' : 'درآمد ماهانه'),
          amount: newTx.amount,
          type: newTx.type,
          frequency: RecurrenceFrequency.monthly,
          dayOfMonth: _selectedDate.day,
          accountId: newTx.accountId,
          categoryId: newTx.categoryId,
          lastTriggerDate: newTx.date,
          isActive: true,
          bookId: provider.activeBookId,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final lang = provider.appLanguage;
    final isPersian = provider.isPersian;
    final isJalali = provider.isJalaliCalendar;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpense = _selectedType == TransactionType.expense;
    final isIncome = _selectedType == TransactionType.income;
    final isTransfer = _selectedType == TransactionType.transfer;
    final isDebt = _selectedType == TransactionType.debtRepayment;

    final currency = provider.currencyName;

    final categories = provider.categories
        .where((c) => c.isExpense == isExpense)
        .toList();

    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        start: 20,
        end: 20,
        top: 12,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Segmented Type Selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  _buildTypeTab(l10n.allExpenses, TransactionType.expense, AppColors.coral, isDark),
                  _buildTypeTab(l10n.allIncomes, TransactionType.income, AppColors.emerald, isDark),
                  _buildTypeTab(l10n.allTransfers, TransactionType.transfer, AppColors.cyan, isDark),
                  _buildTypeTab(l10n.debt, TransactionType.debtRepayment, AppColors.violet, isDark),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Amount Input
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              textAlign: TextAlign.center,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
              decoration: InputDecoration(
                hintText: '${CurrencyFormatter.formatNumber(0, usePersianDigits: isPersian)} $currency',
                suffixText: currency,
                prefixIcon: Icon(
                  isExpense
                      ? Icons.arrow_upward_rounded
                      : (isIncome ? Icons.arrow_downward_rounded : Icons.swap_horiz_rounded),
                  color: isExpense
                      ? AppColors.coral
                      : (isIncome ? AppColors.emerald : AppColors.cyan),
                ),
              ),
            ),
            if (isPersian && CurrencyFormatter.parseAmount(_amountController.text) > 0) ...[
              const SizedBox(height: 6),
              Text(
                CurrencyFormatter.numberToPersianWords(
                  CurrencyFormatter.parseAmount(_amountController.text),
                  currencyLabel: currency,
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.emerald,
                ),
              ),
            ],
            if (isExpense || isIncome) ...[
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: AppColors.emerald,
                title: Text(
                  isPersian ? 'تکرار خودکار ماهانه (قبض / درآمد دوره‌ای)' : 'Repeat Monthly (Recurring Rule)',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                value: _isRecurringMonthly,
                onChanged: (v) => setState(() => _isRecurringMonthly = v),
              ),
            ],
            const SizedBox(height: 16),

            // Account Selection
            if (provider.accounts.isEmpty && !(isExpense && provider.creditWallets.isNotEmpty)) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.gold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.noActiveAccountInBook,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                          ),
                          builder: (_) => const NewAccountSheet(),
                        );
                      },
                      child: Text(l10n.addNewAccount, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ] else if (isTransfer) ...[
              DropdownButtonFormField<String>(
                value: _selectedAccountId,
                decoration: InputDecoration(
                  labelText: l10n.sourceAccountLabel,
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                  filled: true,
                  fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                ),
                dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                items: provider.accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text(
                      '${acc.name} (${CurrencyFormatter.formatAmount(acc.balance, currency: currency, usePersianDigits: isPersian)})',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedAccountId = val),
              ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: const Icon(Icons.arrow_downward_rounded, size: 18, color: AppColors.cyan),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedTargetAccountId,
                decoration: InputDecoration(
                  labelText: l10n.destAccountLabel,
                  prefixIcon: const Icon(Icons.account_balance_outlined, size: 20),
                  filled: true,
                  fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                ),
                dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                items: provider.accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text(
                      '${acc.name} (${CurrencyFormatter.formatAmount(acc.balance, currency: currency, usePersianDigits: isPersian)})',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedTargetAccountId = val),
              ),
            ] else ...[
              if (isExpense && provider.creditWallets.isNotEmpty) ...[
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Center(child: Text(isPersian ? 'کارت / حساب نقد' : 'Bank / Cash')),
                        selected: !_payWithCreditWallet,
                        onSelected: (_) => setState(() => _payWithCreditWallet = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Center(child: Text(isPersian ? 'کیف پول اعتباری' : 'Credit Wallet')),
                        selected: _payWithCreditWallet,
                        selectedColor: AppColors.emerald.withOpacity(0.22),
                        onSelected: (_) {
                          setState(() {
                            _payWithCreditWallet = true;
                            _selectedCreditWalletId ??= provider.creditWallets.first.id;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (isExpense && _payWithCreditWallet && provider.creditWallets.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: _selectedCreditWalletId ?? provider.creditWallets.first.id,
                  decoration: InputDecoration(
                    labelText: isPersian ? 'کیف پول اعتباری (اسنپ‌پی، دیجی‌پی، ...)' : 'Credit Wallet',
                    prefixIcon: const Icon(Icons.credit_score_rounded, size: 20),
                    filled: true,
                    fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  ),
                  dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  items: provider.creditWallets.map((w) {
                    return DropdownMenuItem(
                      value: w.id,
                      child: Text(
                        '${w.name} (${isPersian ? 'آزاد:' : 'Free:'} ${CurrencyFormatter.formatAmount(w.availableCredit, currency: currency, usePersianDigits: isPersian)})',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      final w = provider.creditWallets.firstWhere((e) => e.id == val);
                      setState(() {
                        _selectedCreditWalletId = val;
                        _creditInstallmentsCount = w.brand.defaultInstallmentsCount;
                        _payFirstCreditInstallmentNow = _creditInstallmentsCount > 1;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: _creditInstallmentsCount,
                  decoration: InputDecoration(
                    labelText: isPersian ? 'نحوه تسویه / تعداد اقساط' : 'Installment Plan',
                    prefixIcon: const Icon(Icons.calendar_view_month_rounded, size: 20),
                    filled: true,
                    fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  ),
                  dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  items: [
                    DropdownMenuItem(value: 1, child: Text(isPersian ? 'تک‌قسط (تسویه سر ماه)' : 'Single monthly statement')),
                    DropdownMenuItem(value: 4, child: Text(isPersian ? '۴ قسطه (BNPL)' : '4 Installments (BNPL)')),
                    DropdownMenuItem(value: 6, child: Text(isPersian ? '۶ قسطه' : '6 Installments')),
                    DropdownMenuItem(value: 12, child: Text(isPersian ? '۱۲ قسطه' : '12 Installments')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _creditInstallmentsCount = val;
                        _payFirstCreditInstallmentNow = val > 1;
                      });
                    }
                  },
                ),
                if (_creditInstallmentsCount > 1 && provider.accounts.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isPersian ? 'پرداخت قسط اول از کارت بانکی همین حالا' : 'Pay 1st installment upfront',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    value: _payFirstCreditInstallmentNow,
                    activeColor: AppColors.emerald,
                    onChanged: (val) => setState(() => _payFirstCreditInstallmentNow = val),
                  ),
                ],
              ],
              if ((!isExpense || !_payWithCreditWallet || (_creditInstallmentsCount > 1 && _payFirstCreditInstallmentNow)) && provider.accounts.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedAccountId,
                  decoration: InputDecoration(
                    labelText: (_payWithCreditWallet && isExpense)
                        ? (isPersian ? 'کارت بانکی پرداخت قسط اول' : 'Bank Account for 1st Installment')
                        : l10n.relatedAccountLabel,
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                    filled: true,
                    fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  ),
                  dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  items: provider.accounts.map((acc) {
                    return DropdownMenuItem(
                      value: acc.id,
                      child: Text(
                        '${acc.name} (${CurrencyFormatter.formatAmount(acc.balance, currency: currency, usePersianDigits: isPersian)})',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedAccountId = val),
                ),
              ],
            ],

            if (isDebt && provider.people.isNotEmpty) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedPersonId,
                decoration: InputDecoration(
                  labelText: l10n.contactPersonLabel,
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                  filled: true,
                  fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                ),
                dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                items: provider.people.map((p) {
                  final statusLabel = p.debtBalance > 0
                      ? l10n.creditorLabel
                      : l10n.debtorLabel;
                  return DropdownMenuItem(
                    value: p.id,
                    child: Text(
                      '${p.name} ($statusLabel)',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedPersonId = val),
              ),
            ],

            // Categories (for Expense / Income)
            if (isExpense || isIncome) ...[
              const SizedBox(height: 16),
              Text(
                isExpense ? l10n.expenseCategoriesLabel : l10n.incomeCategoriesLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 90,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = categories[idx];
                    final isSel = cat.id == _selectedCategoryId;
                    final catDisplayName = DefaultCategories.getLocalizedCategoryName(cat.name, lang);
                    return InkWell(
                      onTap: () => setState(() => _selectedCategoryId = cat.id),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 78,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        decoration: BoxDecoration(
                          color: isSel
                              ? (isExpense ? AppColors.coral.withOpacity(0.18) : AppColors.emerald.withOpacity(0.18))
                              : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSel
                                ? (isExpense ? AppColors.coral : AppColors.emerald)
                                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            width: isSel ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              IconHelper.getIcon(cat.iconCodePoint),
                              color: Color(cat.colorValue),
                              size: 24,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              catDisplayName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 14),
            // Description Input
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: l10n.transactionNotePlaceholder,
                prefixIcon: const Icon(Icons.edit_note_rounded, size: 22),
              ),
            ),
            const SizedBox(height: 14),

            // Date Selector Display (Interactive)
            InkWell(
              onTap: () => _pickJalaliDate(context),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.emerald),
                        const SizedBox(width: 8),
                        Text(
                          l10n.transactionDateLabel,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          isJalali
                              ? (isPersian ? CurrencyFormatter.toPersianDigits(_selectedDate.formatFull()) : _selectedDate.formatFull())
                              : '${_selectedDate.toDateTime().year}/${_selectedDate.toDateTime().month.toString().padLeft(2, '0')}/${_selectedDate.toDateTime().day.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Submit Button
            ElevatedButton(
              onPressed: _saveTransaction,
              style: ElevatedButton.styleFrom(
                backgroundColor: isExpense
                    ? AppColors.coral
                    : (isIncome ? AppColors.emerald : AppColors.cyan),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(
                isExpense
                    ? l10n.saveExpenseAction
                    : (isIncome
                        ? l10n.saveIncomeAction
                        : (isTransfer
                            ? l10n.saveTransferAction
                            : l10n.saveDebtAction)),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeTab(String label, TransactionType type, Color activeColor, bool isDark) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTypeChanged(type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? Border.all(color: activeColor, width: 1.5) : null,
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
      ),
    );
  }
}
