import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/commitment_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/app_date_picker_dialog.dart';

class CommitmentsScreen extends StatefulWidget {
  const CommitmentsScreen({super.key});

  @override
  State<CommitmentsScreen> createState() => _CommitmentsScreenState();
}

class _CommitmentsScreenState extends State<CommitmentsScreen> {
  String _filter = 'all'; // all, insurance, purchase, fund, completed

  void _showAddOrEditSheet(BuildContext context, {CommitmentModel? existing}) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    CommitmentType selectedType = existing?.type ?? CommitmentType.insuranceService;
    PaymentFrequency selectedFreq = existing?.frequency ?? PaymentFrequency.monthly;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final counterpartyCtrl = TextEditingController(text: existing?.counterparty ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final countCtrl = TextEditingController(
      text: (existing?.totalInstallments ?? 6).toString(),
    );
    final amountCtrl = TextEditingController(
      text: existing != null && existing.installments.isNotEmpty
          ? CurrencyFormatter.formatNumber(existing.installments.first.amount)
          : '',
    );
    final upfrontCtrl = TextEditingController(
      text: existing != null && existing.upfrontPayment > 0
          ? CurrencyFormatter.formatNumber(existing.upfrontPayment)
          : '',
    );
    final potCtrl = TextEditingController(
      text: existing != null && existing.totalPotAmount > 0
          ? CurrencyFormatter.formatNumber(existing.totalPotAmount)
          : '',
    );
    final turnCtrl = TextEditingController(
      text: existing?.winningTurn != null ? existing!.winningTurn.toString() : '',
    );

    DateTime startDate = existing?.startDate ?? DateTime.now();
    DateTime? customEndDate = existing?.customEndDate;
    bool deductUpfront = false;
    String selectedBankId = provider.accounts.isNotEmpty ? provider.accounts.first.id : '';
    final expenseCats = provider.categories.where((c) => c.isExpense).toList();
    String selectedCatId = existing?.categoryId ??
        (expenseCats.isNotEmpty ? expenseCats.first.id : 'cat_other_exp');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final countVal = int.tryParse(countCtrl.text.trim()) ?? 6;
          final autoEnd = CommitmentModel.generateSchedule(
            startDate: startDate,
            count: countVal,
            installmentAmount: 0,
            frequency: selectedFreq,
          ).last.dueDate;
          final effectiveEnd = customEndDate ?? autoEnd;

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null
                          ? (isPersian ? 'ثبت قسط / تعهد جدید' : 'New Commitment / Installment')
                          : (isPersian ? 'ویرایش تعهد' : 'Edit Commitment'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CommitmentType.values.map((t) {
                        final isSel = t == selectedType;
                        final c = Color(t.defaultColorValue);
                        return ChoiceChip(
                          label: Text(
                            t.nameFor(isPersian),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                              color: isSel ? Colors.white : null,
                            ),
                          ),
                          selected: isSel,
                          selectedColor: c,
                          onSelected: (_) => setSheetState(() => selectedType = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: isPersian
                            ? (selectedType == CommitmentType.insuranceService
                                ? 'عنوان (مثلاً بیمه شخص ثالث پژو)'
                                : selectedType == CommitmentType.familyFund
                                    ? 'عنوان صندوق (مثلاً صندوق فامیلی ۲۰ میلیونی)'
                                    : 'عنوان خرید یا تعهد')
                            : 'Title',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: counterpartyCtrl,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'طرف حساب / شرکت / مدیر صندوق (اختیاری)' : 'Counterparty (Optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: countCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setSheetState(() {}),
                            decoration: InputDecoration(
                              labelText: isPersian ? 'تعداد اقساط' : 'Installments',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: const [ThousandsSeparatorInputFormatter()],
                            decoration: InputDecoration(
                              labelText: isPersian ? 'مبلغ هر قسط' : 'Installment Amount',
                              suffixText: currency,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PaymentFrequency>(
                      isExpanded: true,
                      value: selectedFreq,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'دوره پرداخت' : 'Payment Frequency',
                      ),
                      dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      items: PaymentFrequency.values.map((f) {
                        return DropdownMenuItem(value: f, child: Text(f.labelFor(isPersian)));
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setSheetState(() => selectedFreq = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDialog<DateTime>(
                                context: context,
                                builder: (_) => AppJalaliDatePickerDialog(
                                  initialDate: startDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                ),
                              );
                              if (picked != null) setSheetState(() => startDate = picked);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(isPersian ? 'تاریخ شروع' : 'Start Date', style: const TextStyle(fontSize: 10.5)),
                                  const SizedBox(height: 2),
                                  Text(
                                    JalaliDate.fromDateTime(startDate).formatShort(),
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDialog<DateTime>(
                                context: context,
                                builder: (_) => AppJalaliDatePickerDialog(
                                  initialDate: effectiveEnd,
                                  firstDate: startDate,
                                  lastDate: DateTime(2040),
                                ),
                              );
                              if (picked != null) setSheetState(() => customEndDate = picked);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(isPersian ? 'تاریخ پایان' : 'End Date', style: const TextStyle(fontSize: 10.5)),
                                  const SizedBox(height: 2),
                                  Text(
                                    JalaliDate.fromDateTime(effectiveEnd).formatShort(),
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (selectedType == CommitmentType.familyFund) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: potCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: const [ThousandsSeparatorInputFormatter()],
                        decoration: InputDecoration(
                          labelText: isPersian ? 'مبلغ کل قرعه / جایزه صندوق' : 'Total Fund Pot',
                          suffixText: currency,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: turnCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isPersian ? 'نوبت برنده شدن (اختیاری، مثلاً ۵)' : 'Winning Turn (Optional)',
                        ),
                      ),
                    ],
                    if (existing == null) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: upfrontCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: const [ThousandsSeparatorInputFormatter()],
                        onChanged: (_) => setSheetState(() {}),
                        decoration: InputDecoration(
                          labelText: isPersian ? 'پیش‌پرداخت (اختیاری)' : 'Upfront Payment (Optional)',
                          suffixText: currency,
                        ),
                      ),
                      if (CurrencyFormatter.parseAmount(upfrontCtrl.text) > 0 && provider.accounts.isNotEmpty)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            isPersian ? 'کسر آنی پیش‌پرداخت از کارت بانکی' : 'Deduct upfront from bank',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          value: deductUpfront,
                          activeColor: AppColors.emerald,
                          onChanged: (v) => setSheetState(() => deductUpfront = v),
                        ),
                    ],
                    if (provider.accounts.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: selectedBankId,
                        decoration: InputDecoration(
                          labelText: isPersian ? 'حساب بانکی پیش‌فرض' : 'Default Bank Account',
                        ),
                        dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        items: provider.accounts.map((a) {
                          return DropdownMenuItem(value: a.id, child: Text(a.name));
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setSheetState(() => selectedBankId = v);
                        },
                      ),
                    ],
                    if (expenseCats.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: selectedCatId,
                        decoration: InputDecoration(
                          labelText: isPersian ? 'دسته‌بندی هزینه' : 'Category',
                        ),
                        dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        items: expenseCats.map((c) {
                          return DropdownMenuItem(value: c.id, child: Text(c.name));
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setSheetState(() => selectedCatId = v);
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesCtrl,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'یادداشت / شماره چک یا بیمه‌نامه (اختیاری)' : 'Notes (Optional)',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(selectedType.defaultColorValue),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        final instCount = int.tryParse(countCtrl.text.trim()) ?? 0;
                        final instAmount = CurrencyFormatter.parseAmount(amountCtrl.text);
                        if (title.isEmpty || instCount < 1 || instAmount <= 0) return;

                        final upfront = CurrencyFormatter.parseAmount(upfrontCtrl.text);
                        final pot = CurrencyFormatter.parseAmount(potCtrl.text);
                        final turn = int.tryParse(turnCtrl.text.trim());

                        final schedule = existing != null &&
                                existing.totalInstallments == instCount &&
                                existing.startDate == startDate &&
                                existing.frequency == selectedFreq
                            ? existing.installments
                            : CommitmentModel.generateSchedule(
                                startDate: startDate,
                                count: instCount,
                                installmentAmount: instAmount,
                                frequency: selectedFreq,
                              );

                        if (existing != null) {
                          provider.updateCommitment(existing.copyWith(
                            title: title,
                            type: selectedType,
                            counterparty: counterpartyCtrl.text.trim().isNotEmpty ? counterpartyCtrl.text.trim() : null,
                            notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
                            categoryId: selectedCatId,
                            defaultAccountId: selectedBankId.isNotEmpty ? selectedBankId : null,
                            frequency: selectedFreq,
                            startDate: startDate,
                            customEndDate: customEndDate,
                            installments: schedule,
                            totalPotAmount: pot,
                            winningTurn: turn,
                          ));
                        } else {
                          provider.addCommitment(
                            CommitmentModel(
                              id: 'com_${DateTime.now().millisecondsSinceEpoch}',
                              bookId: provider.activeBookId,
                              title: title,
                              type: selectedType,
                              counterparty: counterpartyCtrl.text.trim().isNotEmpty ? counterpartyCtrl.text.trim() : null,
                              notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
                              categoryId: selectedCatId,
                              defaultAccountId: selectedBankId.isNotEmpty ? selectedBankId : null,
                              frequency: selectedFreq,
                              startDate: startDate,
                              customEndDate: customEndDate,
                              upfrontPayment: upfront,
                              installments: schedule,
                              totalPotAmount: pot,
                              winningTurn: turn,
                            ),
                            deductUpfrontFromAccount: deductUpfront,
                          );
                        }
                        Navigator.of(ctx).pop();
                      },
                      child: Text(isPersian ? 'ذخیره' : 'Save'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showPayInstallmentSheet(
    BuildContext context,
    CommitmentModel commitment,
    CommitmentInstallment inst,
  ) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    if (provider.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPersian ? 'ابتدا یک حساب بانکی ثبت کنید یا از لیست اقساط تیک بزنید' : 'Add a bank account first',
          ),
        ),
      );
      return;
    }

    String selectedBankId = commitment.defaultAccountId != null &&
            provider.accounts.any((a) => a.id == commitment.defaultAccountId)
        ? commitment.defaultAccountId!
        : provider.accounts.first.id;
    final amountCtrl = TextEditingController(text: CurrencyFormatter.formatNumber(inst.amount));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isPersian
                        ? 'پرداخت قسط ${CurrencyFormatter.formatDigits(inst.index, usePersianDigits: true)}: ${commitment.title}'
                        : 'Pay Installment ${inst.index}: ${commitment.title}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: isPersian ? 'مبلغ پرداختی (قابل تغییر به مقدار دلخواه)' : 'Amount',
                      suffixText: currency,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: selectedBankId,
                    decoration: InputDecoration(
                      labelText: isPersian ? 'کسر از حساب بانکی' : 'Bank Account',
                    ),
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    items: provider.accounts.map((a) {
                      return DropdownMenuItem(value: a.id, child: Text(a.name));
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedBankId = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      final val = CurrencyFormatter.parseAmount(amountCtrl.text);
                      if (val <= 0) return;
                      provider.payCommitmentInstallment(
                        commitmentId: commitment.id,
                        installmentIndex: inst.index,
                        customAmount: val,
                        fromAccountId: selectedBankId,
                      );
                      Navigator.of(ctx).pop();
                    },
                    child: Text(isPersian ? 'تأیید و ثبت پرداخت' : 'Confirm Payment'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFundWinSheet(BuildContext context, CommitmentModel commitment) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    if (provider.accounts.isEmpty) return;

    String selectedBankId = provider.accounts.first.id;
    final potCtrl = TextEditingController(
      text: commitment.totalPotAmount > 0
          ? CurrencyFormatter.formatNumber(commitment.totalPotAmount)
          : CurrencyFormatter.formatNumber(commitment.totalCommitmentAmount),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isPersian ? 'ثبت برنده شدن در صندوق: ${commitment.title}' : 'Record Fund Payout',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPersian
                        ? 'مبلغ کل قرعه به حساب بانکی واریز می‌شود و اقساط باقی‌مانده از این لحظه به عنوان بدهی لحاظ می‌گردند.'
                        : 'The lump sum pot is credited to your bank account and remaining installments become debt.',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: potCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: isPersian ? 'مبلغ واریزی قرعه' : 'Payout Amount',
                      suffixText: currency,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: selectedBankId,
                    decoration: InputDecoration(
                      labelText: isPersian ? 'واریز به حساب بانکی' : 'Deposit To Account',
                    ),
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    items: provider.accounts.map((a) {
                      return DropdownMenuItem(value: a.id, child: Text(a.name));
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedBankId = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      final amount = CurrencyFormatter.parseAmount(potCtrl.text);
                      if (amount <= 0) return;
                      provider.markFamilyFundWon(
                        commitmentId: commitment.id,
                        toAccountId: selectedBankId,
                        potAmount: amount,
                      );
                      Navigator.of(ctx).pop();
                    },
                    child: Text(isPersian ? 'ثبت واریز قرعه' : 'Confirm Payout'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditInstallmentAmountDialog(
    BuildContext context,
    CommitmentModel commitment,
    CommitmentInstallment inst,
  ) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;
    final ctrl = TextEditingController(text: CurrencyFormatter.formatNumber(inst.amount));

    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isPersian
              ? 'ویرایش مبلغ قسط ${CurrencyFormatter.formatDigits(inst.index, usePersianDigits: true)}'
              : 'Edit Installment ${inst.index}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          inputFormatters: const [ThousandsSeparatorInputFormatter()],
          decoration: InputDecoration(
            labelText: isPersian ? 'مبلغ جدید قسط' : 'New Amount',
            suffixText: currency,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: Text(isPersian ? 'انصراف' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = CurrencyFormatter.parseAmount(ctrl.text);
              if (val > 0) {
                provider.updateCommitmentInstallmentAmount(commitment.id, inst.index, val);
              }
              Navigator.of(dCtx).pop();
            },
            child: Text(isPersian ? 'ذخیره' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _showScheduleSheet(BuildContext context, CommitmentModel initial) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        return Consumer<AppProvider>(
          builder: (ctx, provider, _) {
            final isPersian = provider.isPersian;
            final currency = provider.currencyName;
            final live = provider.commitments.firstWhere(
              (c) => c.id == initial.id,
              orElse: () => initial,
            );
            final accent = Color(live.type.defaultColorValue);

            return SafeArea(
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.74,
                minChildSize: 0.45,
                maxChildSize: 0.94,
                builder: (_, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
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
                        const SizedBox(height: 14),
                        Text(
                          live.title,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isPersian
                              ? '${CurrencyFormatter.formatDigits(live.paidInstallmentsCount, usePersianDigits: true)} از ${CurrencyFormatter.formatDigits(live.totalInstallments, usePersianDigits: true)} قسط پرداخت‌شده • لمس ردیف برای تغییر وضعیت'
                              : '${live.paidInstallmentsCount}/${live.totalInstallments} paid • Tap row to toggle',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount: live.installments.length,
                            separatorBuilder: (_, __) => Divider(
                              color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder.withOpacity(0.6),
                            ),
                            itemBuilder: (_, idx) {
                              final inst = live.installments[idx];
                              final dueJ = JalaliDate.fromDateTime(inst.dueDate).formatShort();
                              final overdue = inst.isOverdue();

                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => provider.toggleCommitmentInstallment(live.id, inst.index),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: inst.isPaid
                                              ? AppColors.emerald.withOpacity(0.16)
                                              : (overdue ? AppColors.coral.withOpacity(0.16) : accent.withOpacity(0.12)),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: inst.isPaid ? AppColors.emerald : (overdue ? AppColors.coral : accent),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: inst.isPaid
                                            ? const Icon(Icons.check_rounded, size: 18, color: AppColors.emerald)
                                            : Text(
                                                CurrencyFormatter.formatDigits(inst.index, usePersianDigits: isPersian),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: overdue ? AppColors.coral : accent,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isPersian
                                                  ? 'قسط ${CurrencyFormatter.formatDigits(inst.index, usePersianDigits: true)}'
                                                  : 'Installment ${inst.index}',
                                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                            ),
                                            Text(
                                              dueJ,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: overdue
                                                    ? AppColors.coral
                                                    : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.formatAmount(inst.amount, currency: currency, usePersianDigits: isPersian),
                                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 17),
                                        tooltip: isPersian ? 'ویرایش مبلغ قسط' : 'Edit amount',
                                        onPressed: () => _showEditInstallmentAmountDialog(context, live, inst),
                                      ),
                                      if (!inst.isPaid)
                                        IconButton(
                                          icon: const Icon(Icons.account_balance_wallet_outlined, size: 18, color: AppColors.emerald),
                                          tooltip: isPersian ? 'پرداخت از کارت بانکی' : 'Pay from bank',
                                          onPressed: () {
                                            Navigator.of(ctx).pop();
                                            _showPayInstallmentSheet(context, live, inst);
                                          },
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
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    final filtered = provider.commitments.where((c) {
      switch (_filter) {
        case 'insurance':
          return c.type == CommitmentType.insuranceService && !c.isCompleted;
        case 'purchase':
          return c.type == CommitmentType.installmentPurchase && !c.isCompleted;
        case 'fund':
          return c.type == CommitmentType.familyFund && !c.isCompleted;
        case 'completed':
          return c.isCompleted;
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isPersian ? 'اقساط و تعهدات' : 'Installments & Commitments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.gold),
            onPressed: () => _showAddOrEditSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isPersian ? 'مانده تعهدات' : 'Remaining Debt', style: const TextStyle(fontSize: 11.5)),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.formatAmount(provider.totalCommitmentsDebt, currency: currency, usePersianDigits: isPersian),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.coral),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isPersian ? 'پس‌انداز صندوق‌ها' : 'Fund Savings', style: const TextStyle(fontSize: 11.5)),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.formatAmount(provider.totalCommitmentsAsset, currency: currency, usePersianDigits: isPersian),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.emerald),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip('all', isPersian ? 'همه' : 'All'),
                const SizedBox(width: 8),
                _chip('insurance', isPersian ? 'بیمه و خدمات' : 'Insurance'),
                const SizedBox(width: 8),
                _chip('purchase', isPersian ? 'خرید قسطی' : 'Purchases'),
                const SizedBox(width: 8),
                _chip('fund', isPersian ? 'صندوق خانگی' : 'Family Funds'),
                const SizedBox(width: 8),
                _chip('completed', isPersian ? 'تکمیل‌شده' : 'Completed'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                children: [
                  Icon(Icons.assignment_turned_in_rounded, size: 46, color: AppColors.gold.withOpacity(0.8)),
                  const SizedBox(height: 12),
                  Text(
                    isPersian ? 'موردی ثبت نشده است' : 'No commitments recorded',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPersian
                        ? 'بیمه ماشین، خرید قسطی، شهریه یا صندوق وام خانگی خود را با تاریخ شروع، پایان و جدول اقساط ثبت کنید.'
                        : 'Track car insurance, installment purchases, or family funds with custom schedules.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () => _showAddOrEditSheet(context),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(isPersian ? 'ثبت اولین مورد' : 'Add First Commitment'),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((c) {
              final accent = Color(c.type.defaultColorValue);
              final startJ = JalaliDate.fromDateTime(c.startDate).formatShort();
              final endJ = JalaliDate.fromDateTime(c.effectiveEndDate).formatShort();
              final next = c.nextUnpaidInstallment;
              final overdue = c.isOverdue();

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: overdue ? AppColors.coral : accent.withOpacity(0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            c.type.nameFor(isPersian),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent),
                          ),
                        ),
                        if (overdue) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.coral.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isPersian ? 'تأخیر در سررسید' : 'Overdue',
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.coral),
                            ),
                          ),
                        ],
                        const Spacer(),
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _showAddOrEditSheet(context, existing: c);
                            if (v == 'delete') provider.deleteCommitment(c.id);
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'edit', child: Text(isPersian ? 'ویرایش' : 'Edit')),
                            PopupMenuItem(value: 'delete', child: Text(isPersian ? 'حذف' : 'Delete')),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(c.title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                    if (c.counterparty != null)
                      Text(
                        c.counterparty!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      isPersian
                          ? 'شروع: $startJ • پایان: $endJ • ${c.frequency.labelFor(true)}'
                          : 'Start: $startJ • End: $endJ • ${c.frequency.labelFor(false)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: c.progressRatio,
                        minHeight: 7,
                        backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(c.isCompleted ? AppColors.emerald : accent),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isPersian
                              ? 'پرداخت‌شده: ${CurrencyFormatter.formatAmount(c.paidInstallmentsAmount, currency: currency, usePersianDigits: true)}'
                              : 'Paid: ${CurrencyFormatter.formatAmount(c.paidInstallmentsAmount, currency: currency, usePersianDigits: false)}',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.emerald),
                        ),
                        Text(
                          isPersian
                              ? 'مانده: ${CurrencyFormatter.formatAmount(c.remainingAmount, currency: currency, usePersianDigits: true)}'
                              : 'Left: ${CurrencyFormatter.formatAmount(c.remainingAmount, currency: currency, usePersianDigits: false)}',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.coral),
                        ),
                      ],
                    ),
                    if (c.type == CommitmentType.familyFund) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: (c.hasWon ? AppColors.gold : AppColors.emerald).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              c.hasWon ? Icons.emoji_events_rounded : Icons.hourglass_top_rounded,
                              size: 16,
                              color: c.hasWon ? AppColors.gold : AppColors.emerald,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                c.hasWon
                                    ? (isPersian ? 'برنده شده • در حال بازپرداخت اقساط' : 'Won • Repaying installments')
                                    : (isPersian ? 'در نوبت قرعه‌کشی (پس‌انداز فعال)' : 'Waiting for payout'),
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (!c.hasWon)
                              TextButton(
                                onPressed: () => _showFundWinSheet(context, c),
                                child: Text(isPersian ? 'برنده شدم' : 'Won!'),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showScheduleSheet(context, c),
                            icon: const Icon(Icons.list_alt_rounded, size: 17),
                            label: Text(isPersian ? 'لیست اقساط' : 'Schedule', style: const TextStyle(fontSize: 12.5)),
                          ),
                        ),
                        if (next != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => _showPayInstallmentSheet(context, c, next),
                              icon: const Icon(Icons.payment_rounded, size: 17),
                              label: Text(isPersian ? 'پرداخت قسط' : 'Pay Next', style: const TextStyle(fontSize: 12.5)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _chip(String key, String label) {
    final isSel = _filter == key;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
      selected: isSel,
      onSelected: (_) => setState(() => _filter = key),
    );
  }
}

