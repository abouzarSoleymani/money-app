import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/financial_math.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/loan_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/app_date_picker_dialog.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  // APR Calculator State
  final TextEditingController _calcPrincipalCtrl = TextEditingController(text: '100000000');
  final TextEditingController _calcPaymentCtrl = TextEditingController(text: '3600000');
  final TextEditingController _calcMonthsCtrl = TextEditingController(text: '36');

  double _calculatedApr = 0.0;
  double _totalInterest = 0.0;
  bool _showMonthlyLoanReport = false;

  @override
  void initState() {
    super.initState();
    _runAprCalculation();
  }

  @override
  void dispose() {
    _calcPrincipalCtrl.dispose();
    _calcPaymentCtrl.dispose();
    _calcMonthsCtrl.dispose();
    super.dispose();
  }

  void _runAprCalculation() {
    final p = CurrencyFormatter.parseAmount(_calcPrincipalCtrl.text);
    final a = CurrencyFormatter.parseAmount(_calcPaymentCtrl.text);
    final n = int.tryParse(_calcMonthsCtrl.text.trim()) ?? 0;

    if (p > 0 && a > 0 && n > 0) {
      final apr = FinancialMath.calculateImpliedApr(
        principal: p,
        monthlyPayment: a,
        months: n,
      );
      final totalPaid = a * n;
      setState(() {
        _calculatedApr = apr;
        _totalInterest = (totalPaid - p).clamp(0.0, double.infinity);
      });
    }
  }

  void _showAddOrEditLoanDialog(BuildContext context, {LoanModel? existingLoan}) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;

    final nameCtrl = TextEditingController(text: existingLoan?.name ?? '');
    final principalCtrl = TextEditingController(
      text: existingLoan != null ? CurrencyFormatter.formatNumber(existingLoan.principal, usePersianDigits: isPersian) : '',
    );
    final paymentCtrl = TextEditingController(
      text: existingLoan != null ? CurrencyFormatter.formatNumber(existingLoan.installmentAmount, usePersianDigits: isPersian) : '',
    );
    final monthsCtrl = TextEditingController(
      text: existingLoan != null ? existingLoan.totalInstallments.toString() : '',
    );
    final lenderCtrl = TextEditingController(text: existingLoan?.lenderName ?? '');
    DateTime startDate = existingLoan?.startDate ?? DateTime.now();
    DateTime? customEndDate = existingLoan?.customEndDate;
    String? selectedAccountId = existingLoan?.accountId ?? (provider.accounts.isNotEmpty ? provider.accounts.first.id : null);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final derivedDueDay = provider.isJalaliCalendar ? JalaliDate.fromDateTime(startDate).day : startDate.day;
            final startJ = JalaliDate.fromDateTime(startDate);
            final months = int.tryParse(CurrencyFormatter.toEnglishDigits(monthsCtrl.text.trim())) ?? 0;
            final lastOffset = months > 0 ? months - 1 : 0;
            final computedEndG = LoanModel.computeGregorianInstallmentDate(startDate, lastOffset, derivedDueDay);
            final effectiveEndG = customEndDate ?? computedEndG;
            final effectiveEndJ = JalaliDate.fromDateTime(effectiveEndG);

            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                existingLoan == null ? l10n.newLoanDialogTitle : l10n.editLoanDialogTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(labelText: l10n.loanTitleInputLabel),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: principalCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [ThousandsSeparatorInputFormatter()],
                      decoration: InputDecoration(
                        labelText: l10n.principalAmountInputLabel,
                        suffixText: currency,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: paymentCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [ThousandsSeparatorInputFormatter()],
                      decoration: InputDecoration(
                        labelText: l10n.monthlyInstallmentInputLabel,
                        suffixText: currency,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: monthsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.totalInstallmentsInputLabel),
                      onChanged: (_) => setDialogState(() {}),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: lenderCtrl,
                      decoration: InputDecoration(labelText: l10n.lenderNameInputLabel),
                    ),
                    const SizedBox(height: 12),

                    // Start Date Picker
                    InkWell(
                      onTap: () async {
                        final picked = await showAppDatePicker(
                          context: dialogContext,
                          initialDate: startDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null && dialogContext.mounted) {
                          setDialogState(() {
                            startDate = picked;
                            if (customEndDate != null && customEndDate!.isBefore(startDate)) {
                              customEndDate = null;
                            }
                          });
                        }
                      },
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
                            Text(l10n.startDateLabel, style: const TextStyle(fontSize: 12)),
                            Text(
                              provider.isJalaliCalendar
                                  ? (isPersian ? CurrencyFormatter.toPersianDigits(startJ.formatShort()) : startJ.formatShort())
                                  : '${startDate.year}/${startDate.month.toString().padLeft(2, '0')}/${startDate.day.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.violet),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Editable End Date (Computed or Custom)
                    InkWell(
                      onTap: () async {
                        final safeInitial = effectiveEndG.isBefore(startDate) ? startDate : effectiveEndG;
                        final picked = await showAppDatePicker(
                          context: dialogContext,
                          initialDate: safeInitial,
                          firstDate: startDate,
                          lastDate: DateTime(2050),
                        );
                        if (picked != null && dialogContext.mounted) {
                          setDialogState(() => customEndDate = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.violet.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.violet.withOpacity(0.25)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(l10n.approximateEndDateLabel, style: const TextStyle(fontSize: 11, color: AppColors.violet)),
                                if (customEndDate != null)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4, left: 4),
                                    child: InkWell(
                                      onTap: () => setDialogState(() => customEndDate = null),
                                      child: const Icon(Icons.restart_alt_rounded, size: 15, color: AppColors.violet),
                                    ),
                                  ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  provider.isJalaliCalendar
                                      ? (isPersian ? CurrencyFormatter.toPersianDigits(effectiveEndJ.formatShort()) : effectiveEndJ.formatShort())
                                      : CurrencyFormatter.formatDigits(
                                          '${effectiveEndG.year}/${effectiveEndG.month.toString().padLeft(2, '0')}/${effectiveEndG.day.toString().padLeft(2, '0')}',
                                          usePersianDigits: isPersian,
                                        ),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.violet),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.edit_calendar_outlined, size: 14, color: AppColors.violet),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Account for deduction
                    if (provider.accounts.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: selectedAccountId,
                        decoration: InputDecoration(
                          labelText: l10n.linkedDeductionAccount,
                          prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                        ),
                        dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        items: provider.accounts.map((acc) {
                          return DropdownMenuItem(
                            value: acc.id,
                            child: Text(acc.name, style: const TextStyle(fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (val) => setDialogState(() => selectedAccountId = val),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    final p = CurrencyFormatter.parseAmount(principalCtrl.text);
                    final a = CurrencyFormatter.parseAmount(paymentCtrl.text);
                    final n = int.tryParse(monthsCtrl.text.trim()) ?? 0;
                    if (nameCtrl.text.trim().isNotEmpty && p > 0 && a > 0 && n > 0) {
                      final implied = FinancialMath.calculateImpliedApr(
                        principal: p,
                        monthlyPayment: a,
                        months: n,
                      );

                      if (existingLoan == null) {
                        final newLoan = LoanModel(
                          id: 'loan_${DateTime.now().millisecondsSinceEpoch}',
                          bookId: provider.activeBookId,
                          name: nameCtrl.text.trim(),
                          principal: p,
                          totalInstallments: n,
                          installmentAmount: a,
                          calculatedImpliedApr: implied,
                          startDate: startDate,
                          dueDay: derivedDueDay,
                          customEndDate: customEndDate,
                          accountId: selectedAccountId,
                          lenderName: lenderCtrl.text.trim().isNotEmpty ? lenderCtrl.text.trim() : null,
                        );
                        provider.addLoan(newLoan);
                      } else {
                        final updated = existingLoan.copyWith(
                          name: nameCtrl.text.trim(),
                          principal: p,
                          totalInstallments: n,
                          installmentAmount: a,
                          calculatedImpliedApr: implied,
                          startDate: startDate,
                          dueDay: derivedDueDay,
                          customEndDate: customEndDate,
                          clearCustomEndDate: customEndDate == null,
                          accountId: selectedAccountId,
                          lenderName: lenderCtrl.text.trim().isNotEmpty ? lenderCtrl.text.trim() : null,
                        );
                        provider.updateLoan(updated);
                      }
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.violet,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(existingLoan == null ? l10n.submitLoanAction : l10n.saveChanges),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteLoan(BuildContext context, LoanModel loan) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.deleteLoanDialogTitle),
          content: Text('${l10n.deleteLoanDialogConfirm} «${loan.name}»'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().deleteLoan(loan.id);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral, foregroundColor: Colors.white),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
  }

  void _showPayInstallmentSheet(BuildContext context, LoanModel loan) {
    final l10n = context.l10n;
    final provider = context.read<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;
    String? chosenAccountId = loan.accountId ?? (provider.accounts.isNotEmpty ? provider.accounts.first.id : null);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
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
                      '${l10n.payInstallmentModalTitle} ${loan.name}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l10n.installmentAmountLabel),
                          Text(
                            CurrencyFormatter.formatAmount(loan.installmentAmount, currency: currency, usePersianDigits: isPersian),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.emerald),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (provider.accounts.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        value: chosenAccountId,
                        decoration: InputDecoration(
                          labelText: l10n.deductFromAccountPrompt,
                          prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                        ),
                        dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        items: provider.accounts.map((acc) {
                          return DropdownMenuItem(
                            value: acc.id,
                            child: Text('${acc.name} (${CurrencyFormatter.formatAmount(acc.balance, currency: currency, usePersianDigits: isPersian)})'),
                          );
                        }).toList(),
                        onChanged: (val) => setSheetState(() => chosenAccountId = val),
                      ),
                    ] else ...[
                      Text(
                        l10n.noAccountDeductWarning,
                        style: const TextStyle(fontSize: 12, color: AppColors.gold),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        provider.payLoanInstallment(loan.id, accountId: chosenAccountId);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.installmentPaidToast),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(l10n.confirmAndPayInstallment, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAmortizationSchedule(BuildContext context, LoanModel initialLoan) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        return Consumer<AppProvider>(
          builder: (_, provider, __) {
            final loan = provider.loans.firstWhere(
              (l) => l.id == initialLoan.id,
              orElse: () => initialLoan,
            );
            final isJalali = provider.isJalaliCalendar;
            final isPersian = provider.isPersian;
            final currency = provider.currencyName;

            final schedule = FinancialMath.generateAmortizationSchedule(
              principal: loan.principal,
              monthlyPayment: loan.installmentAmount,
              aprPercent: loan.calculatedImpliedApr,
              months: loan.totalInstallments,
            );

            return DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.96,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.violet.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.table_chart_rounded, color: AppColors.violet, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l10n.amortizationSchedule}: ${loan.name}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                              Text(
                                '${CurrencyFormatter.formatDigits(loan.paidInstallments, usePersianDigits: isPersian)} ${l10n.installmentsOf} ${CurrencyFormatter.formatDigits(loan.totalInstallments, usePersianDigits: isPersian)} ${l10n.installmentsPaidLabel}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Summary KPI Cards
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildAmortKpi(
                          title: l10n.totalLoanAmount,
                          value: CurrencyFormatter.formatNumber(loan.principal, usePersianDigits: isPersian),
                          currency: currency,
                          isDark: isDark,
                        ),
                        Container(width: 1, height: 36, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        _buildAmortKpi(
                          title: l10n.totalLoanInterest,
                          value: CurrencyFormatter.formatNumber(loan.totalInterestCost, usePersianDigits: isPersian),
                          currency: currency,
                          isDark: isDark,
                          valueColor: AppColors.coral,
                        ),
                        Container(width: 1, height: 36, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        _buildAmortKpi(
                          title: l10n.totalRepayment,
                          value: CurrencyFormatter.formatNumber(loan.totalLoanCost, usePersianDigits: isPersian),
                          currency: currency,
                          isDark: isDark,
                          valueColor: AppColors.emerald,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),

                  // Schedule List
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: schedule.length,
                      separatorBuilder: (_, __) => Divider(
                        color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder.withOpacity(0.6),
                      ),
                      itemBuilder: (context, idx) {
                        final row = schedule[idx];
                        final isPaid = row.monthIndex <= loan.paidInstallments;
                        final isCurrent = row.monthIndex == loan.paidInstallments + 1;

                        String formattedDate = '';
                        if (isJalali) {
                          final jDate = LoanModel.computeJalaliInstallmentDate(loan.startDate, row.monthIndex - 1, loan.dueDay);
                          formattedDate = jDate.formatShort();
                          if (isPersian) {
                            formattedDate = CurrencyFormatter.toPersianDigits(formattedDate);
                          }
                        } else {
                          final gDate = LoanModel.computeGregorianInstallmentDate(loan.startDate, row.monthIndex - 1, loan.dueDay);
                          formattedDate = '${gDate.year}/${gDate.month.toString().padLeft(2, '0')}/${gDate.day.toString().padLeft(2, '0')}';
                          if (isPersian) {
                            formattedDate = CurrencyFormatter.toPersianDigits(formattedDate);
                          }
                        }

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            final nextPaid = isPaid ? row.monthIndex - 1 : row.monthIndex;
                            provider.setLoanPaidInstallments(loan.id, nextPaid);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isPaid
                                        ? AppColors.emerald.withOpacity(0.15)
                                        : (isCurrent
                                            ? AppColors.violet.withOpacity(0.18)
                                            : (isDark ? AppColors.darkElevated : AppColors.lightElevated)),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isPaid
                                          ? AppColors.emerald
                                          : (isCurrent
                                              ? AppColors.violet
                                              : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                                      width: isCurrent ? 1.5 : 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: isPaid
                                      ? const Icon(Icons.check_rounded, color: AppColors.emerald, size: 20)
                                      : Text(
                                          CurrencyFormatter.formatDigits(row.monthIndex, usePersianDigits: isPersian),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: isCurrent
                                                ? AppColors.violet
                                                : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                                          ),
                                        ),
                                ),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          '${l10n.installmentNumber} ${CurrencyFormatter.formatDigits(row.monthIndex, usePersianDigits: isPersian)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: isPaid
                                                ? AppColors.emerald.withOpacity(0.12)
                                                : (isCurrent
                                                    ? AppColors.violet.withOpacity(0.12)
                                                    : (isDark ? AppColors.darkBorder.withOpacity(0.4) : AppColors.lightBorder)),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            isPaid
                                                ? l10n.statusPaid
                                                : (isCurrent
                                                    ? l10n.statusCurrent
                                                    : l10n.statusUpcoming),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: isPaid
                                                  ? AppColors.emerald
                                                  : (isCurrent
                                                      ? AppColors.violet
                                                      : (isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.event_rounded,
                                          size: 13,
                                          color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          formattedDate,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${l10n.principalShort}: ${CurrencyFormatter.formatNumber(row.principalPaid, usePersianDigits: isPersian)} | ${l10n.interestShort}: ${CurrencyFormatter.formatNumber(row.interestPaid, usePersianDigits: isPersian)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${l10n.remainingShort}: ${CurrencyFormatter.formatNumber(row.remainingBalance, usePersianDigits: isPersian)} $currency',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.gold,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
          },
        );
      },
    );
  }

  Widget _buildAmortKpi({
    required String title,
    required String value,
    required String currency,
    required bool isDark,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              ),
            ),
            const SizedBox(width: 3),
            Text(
              currency,
              style: TextStyle(
                fontSize: 9,
                color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isJalali = provider.isJalaliCalendar;
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(l10n.loansAndAprScreenTitle),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // APR Calculator Section
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.violet.withOpacity(0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.violet.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.calculate_rounded, color: AppColors.violet, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.impliedAprCardTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _calcPrincipalCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: l10n.loanPrincipalPLabel,
                      suffixText: currency,
                    ),
                    onChanged: (_) => _runAprCalculation(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _calcPaymentCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [ThousandsSeparatorInputFormatter()],
                          decoration: InputDecoration(
                            labelText: l10n.installmentALabel,
                            suffixText: currency,
                          ),
                          onChanged: (_) => _runAprCalculation(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _calcMonthsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.durationNLabel,
                          ),
                          onChanged: (_) => _runAprCalculation(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // APR Result Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.violet.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.violet.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.calculatedAprLabel,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            Text(
                              '${CurrencyFormatter.formatNumber(_calculatedApr, usePersianDigits: isPersian, decimalDigits: 2)}٪',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.violet,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.totalSurplusCostLabel,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatAmount(_totalInterest, currency: currency, usePersianDigits: isPersian),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.gold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Active Loans Header
            if (provider.loans.isNotEmpty) ...[
              _buildLoanPortfolioReportCard(
                loans: provider.loans,
                isJalali: isJalali,
                isPersian: isPersian,
                currency: currency,
                isDark: isDark,
              ),
              const SizedBox(height: 18),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.activeLoansSection,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showAddOrEditLoanDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.violet),
                  label: Text(
                    l10n.newLoanButton,
                    style: const TextStyle(color: AppColors.violet, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Loan List or Zero-Mock Empty State
            if (provider.loans.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(Icons.account_balance_outlined, size: 36, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                    const SizedBox(height: 8),
                    Text(
                      l10n.noLoansInBook,
                      style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _showAddOrEditLoanDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.registerFirstLoan),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.violet,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...provider.loans.map((loan) {
                final isOverdue = loan.isOverdueAt(null, isJalali);
                final overdueDays = loan.overdueDaysAt(null, isJalali);
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isOverdue ? AppColors.coral : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      width: isOverdue ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        loan.name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (isOverdue) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.coral.withOpacity(0.16),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isPersian
                                              ? 'معوق (${CurrencyFormatter.formatDigits(overdueDays, usePersianDigits: true)} روز)'
                                              : 'Overdue (${overdueDays}d)',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.coral,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (loan.lenderName != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${l10n.lenderPrefix} ${loan.lenderName}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.violet.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'APR: ${CurrencyFormatter.formatNumber(loan.calculatedImpliedApr, usePersianDigits: isPersian, decimalDigits: 1)}٪',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.violet),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'edit') {
                                    _showAddOrEditLoanDialog(context, existingLoan: loan);
                                  } else if (action == 'delete') {
                                    _confirmDeleteLoan(context, loan);
                                  }
                                },
                                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        const Icon(Icons.edit_outlined, size: 18),
                                        const SizedBox(width: 8),
                                        Text(l10n.editLoanAction),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        const Icon(Icons.delete_outline, size: 18, color: AppColors.coral),
                                        const SizedBox(width: 8),
                                        Text(l10n.deleteLoanAction, style: const TextStyle(color: AppColors.coral)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Dates section (Start, End, Next Due)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${l10n.startDatePrefix} ${isJalali ? (isPersian ? CurrencyFormatter.toPersianDigits(loan.jalaliStartDate) : loan.jalaliStartDate) : '${loan.startDate.year}/${loan.startDate.month.toString().padLeft(2, '0')}/${loan.startDate.day.toString().padLeft(2, '0')}'}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.endDatePrefix} ${isJalali ? (isPersian ? CurrencyFormatter.toPersianDigits(loan.jalaliEndDate) : loan.jalaliEndDate) : CurrencyFormatter.formatDigits('${loan.endDate.year}/${loan.endDate.month.toString().padLeft(2, '0')}/${loan.endDate.day.toString().padLeft(2, '0')}', usePersianDigits: isPersian)}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (isOverdue ? AppColors.coral : AppColors.gold).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isOverdue ? Icons.warning_amber_rounded : Icons.event_available_rounded,
                                    size: 14,
                                    color: isOverdue ? AppColors.coral : AppColors.gold,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${l10n.nextDueDatePrefix} ${isJalali ? (isPersian ? CurrencyFormatter.toPersianDigits(loan.jalaliNextDueDate) : loan.jalaliNextDueDate) : CurrencyFormatter.formatDigits('${loan.nextDueDate.year}/${loan.nextDueDate.month.toString().padLeft(2, '0')}/${loan.nextDueDate.day.toString().padLeft(2, '0')}', usePersianDigits: isPersian)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isOverdue ? AppColors.coral : AppColors.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Loan Total & Remaining Installments Summary
                      Row(
                        children: [
                          Expanded(
                            child: _buildReportStatBox(
                              label: isPersian ? 'مبلغ کل وام' : 'Total Loan',
                              value: CurrencyFormatter.formatAmount(
                                loan.totalLoanCost,
                                currency: currency,
                                usePersianDigits: isPersian,
                              ),
                              color: AppColors.violet,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildReportStatBox(
                              label: isPersian ? 'مانده اقساط' : 'Remaining',
                              value: CurrencyFormatter.formatAmount(
                                loan.remainingDebt,
                                currency: currency,
                                usePersianDigits: isPersian,
                              ),
                              color: isOverdue ? AppColors.coral : AppColors.emerald,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: loan.progressRatio,
                          backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightBorder,
                          valueColor: const AlwaysStoppedAnimation(AppColors.violet),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${l10n.installmentsCountLabel} ${CurrencyFormatter.formatDigits(loan.paidInstallments, usePersianDigits: isPersian)} ${l10n.installmentsOf} ${CurrencyFormatter.formatDigits(loan.totalInstallments, usePersianDigits: isPersian)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          Text(
                            '${l10n.eachInstallmentPrefix} ${CurrencyFormatter.formatAmount(loan.installmentAmount, currency: currency, usePersianDigits: isPersian)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showAmortizationSchedule(context, loan),
                              icon: const Icon(Icons.table_chart_rounded, size: 16),
                              label: Text(l10n.scheduleTableButton, style: const TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: loan.isFullyPaid
                                  ? null
                                  : () => _showPayInstallmentSheet(context, loan),
                              icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                              label: Text(
                                loan.isFullyPaid
                                    ? l10n.settledStatus
                                    : l10n.payInstallment,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.emerald,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanPortfolioReportCard({
    required List<LoanModel> loans,
    required bool isJalali,
    required bool isPersian,
    required String currency,
    required bool isDark,
  }) {
    final summary = LoanPortfolioSummary.compute(loans, isJalali: isJalali);
    final paidAmount = _showMonthlyLoanReport ? summary.currentMonthPaid : summary.totalPaid;
    final remainingAmount = _showMonthlyLoanReport ? summary.currentMonthRemaining : summary.totalRemaining;
    final totalAmount = _showMonthlyLoanReport ? summary.currentMonthDueTotal : summary.totalLoanCost;
    final progress = _showMonthlyLoanReport ? summary.currentMonthProgress : summary.overallProgress;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: summary.overdueCount > 0
              ? AppColors.coral.withOpacity(0.6)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_outline_rounded, color: AppColors.violet, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isPersian ? 'گزارش وضعیت وام‌ها' : 'Loans Report',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              if (summary.overdueCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isPersian
                        ? '${CurrencyFormatter.formatDigits(summary.overdueCount, usePersianDigits: true)} وام معوق'
                        : '${summary.overdueCount} overdue',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.coral),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                label: Text(isPersian ? 'کل وام‌ها' : 'All Loans', style: const TextStyle(fontSize: 12)),
              ),
              ButtonSegment(
                value: true,
                label: Text(isPersian ? 'ماه جاری' : 'This Month', style: const TextStyle(fontSize: 12)),
              ),
            ],
            selected: {_showMonthlyLoanReport},
            onSelectionChanged: (s) => setState(() => _showMonthlyLoanReport = s.first),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildReportStatBox(
                  label: isPersian ? 'پرداخت‌شده' : 'Paid',
                  value: CurrencyFormatter.formatAmount(paidAmount, currency: currency, usePersianDigits: isPersian),
                  color: AppColors.emerald,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildReportStatBox(
                  label: isPersian ? 'باقی‌مانده' : 'Remaining',
                  value: CurrencyFormatter.formatAmount(remainingAmount, currency: currency, usePersianDigits: isPersian),
                  color: AppColors.coral,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isPersian
                    ? (_showMonthlyLoanReport ? 'مجموع اقساط این ماه:' : 'مجموع کل بازپرداخت:')
                    : (_showMonthlyLoanReport ? 'This Month Total:' : 'Total Repayment:'),
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                CurrencyFormatter.formatAmount(totalAmount, currency: currency, usePersianDigits: isPersian),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightBorder,
              valueColor: const AlwaysStoppedAnimation(AppColors.emerald),
              minHeight: 7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportStatBox({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
