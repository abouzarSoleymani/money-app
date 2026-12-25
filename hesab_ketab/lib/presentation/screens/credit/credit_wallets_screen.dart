import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/models/credit_wallet_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/app_date_picker_dialog.dart';

class CreditWalletsScreen extends StatelessWidget {
  const CreditWalletsScreen({super.key});

  void _showWalletDialog(BuildContext context, {CreditWalletModel? existing}) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    CreditProviderBrand selectedBrand = existing?.brand ?? CreditProviderBrand.snappPay;
    CreditBillingCycle selectedCycle = existing?.billingCycle ?? selectedBrand.defaultBillingCycle;
    final nameCtrl = TextEditingController(
      text: existing?.name ?? selectedBrand.nameFor(isPersian),
    );
    final limitCtrl = TextEditingController(
      text: existing != null ? CurrencyFormatter.formatNumber(existing.creditLimit) : '',
    );
    final usedCtrl = TextEditingController(
      text: existing != null && existing.usedCredit > 0
          ? CurrencyFormatter.formatNumber(existing.usedCredit)
          : '',
    );
    final dueDayCtrl = TextEditingController(
      text: (existing?.dueDay ?? 1).toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              existing == null
                  ? (isPersian ? 'افزودن کیف پول اعتباری' : 'Add Credit Wallet')
                  : (isPersian ? 'ویرایش کیف پول اعتباری' : 'Edit Credit Wallet'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isPersian ? 'انتخاب سرویس‌دهنده:' : 'Select Provider:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CreditProviderBrand.values.map((b) {
                      final isSel = b == selectedBrand;
                      final c = Color(b.defaultColorValue);
                      return ChoiceChip(
                        label: Text(
                          b.nameFor(isPersian),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                            color: isSel ? Colors.white : null,
                          ),
                        ),
                        selected: isSel,
                        selectedColor: c,
                        onSelected: (_) {
                          setDialogState(() {
                            selectedBrand = b;
                            selectedCycle = b.defaultBillingCycle;
                            if (existing == null) {
                              nameCtrl.text = b.nameFor(isPersian);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: isPersian ? 'عنوان کیف پول' : 'Wallet Name',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: limitCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: isPersian ? 'سقف کل اعتبار' : 'Credit Limit',
                      suffixText: currency,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usedCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: isPersian ? 'بدهی فعلی (اختیاری)' : 'Current Used Credit (Optional)',
                      hintText: '۰',
                      suffixText: currency,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CreditBillingCycle>(
                    isExpanded: true,
                    value: selectedCycle,
                    decoration: InputDecoration(
                      labelText: isPersian ? 'الگوی سررسید ماهانه' : 'Billing Cycle',
                    ),
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    items: [
                      DropdownMenuItem(
                        value: CreditBillingCycle.endOfMonthGrace5,
                        child: Text(isPersian ? 'پایان ماه + ۵ روز مهلت (اسنپ‌پی/ترب‌پی/تپسی)' : 'End of month + 5d grace'),
                      ),
                      DropdownMenuItem(
                        value: CreditBillingCycle.firstToFifth,
                        child: Text(isPersian ? '۱ تا ۵ هر ماه (دیجی‌پی)' : '1st–5th of month'),
                      ),
                      DropdownMenuItem(
                        value: CreditBillingCycle.customDay,
                        child: Text(isPersian ? 'روز دلخواه در ماه' : 'Custom day of month'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedCycle = val);
                    },
                  ),
                  if (selectedCycle == CreditBillingCycle.customDay) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: dueDayCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'روز سررسید (۱ تا ۳۰)' : 'Due Day (1-30)',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(isPersian ? 'انصراف' : 'Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(selectedBrand.defaultColorValue),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final limit = CurrencyFormatter.parseAmount(limitCtrl.text);
                  final used = CurrencyFormatter.parseAmount(usedCtrl.text);
                  final dueDay = (int.tryParse(dueDayCtrl.text.trim()) ?? 1).clamp(1, 30);
                  if (name.isEmpty || limit <= 0) return;

                  if (existing != null) {
                    provider.updateCreditWallet(existing.copyWith(
                      name: name,
                      brand: selectedBrand,
                      creditLimit: limit,
                      usedCredit: used,
                      billingCycle: selectedCycle,
                      dueDay: dueDay,
                      colorValue: selectedBrand.defaultColorValue,
                    ));
                  } else {
                    provider.addCreditWallet(CreditWalletModel(
                      id: 'cw_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      brand: selectedBrand,
                      creditLimit: limit,
                      usedCredit: used,
                      billingCycle: selectedCycle,
                      dueDay: dueDay,
                      colorValue: selectedBrand.defaultColorValue,
                      bookId: provider.activeBookId,
                    ));
                  }
                  Navigator.of(ctx).pop();
                },
                child: Text(isPersian ? 'ذخیره' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRecordPurchaseSheet(BuildContext context, CreditWalletModel wallet) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    int installments = wallet.brand.defaultInstallmentsCount;
    bool payFirstNow = installments > 1;
    String selectedBankId = provider.accounts.isNotEmpty ? provider.accounts.first.id : '';
    final expenseCategories = provider.categories.where((c) => c.isExpense).toList();
    String selectedCatId = expenseCategories.isNotEmpty ? expenseCategories.first.id : 'cat_shopping';
    DateTime selectedPurchaseDate = DateTime.now();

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
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isPersian ? 'خرید اعتباری با ${wallet.name}' : 'Credit Purchase (${wallet.name})',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'عنوان خرید / هزینه' : 'Purchase Title',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [ThousandsSeparatorInputFormatter()],
                      decoration: InputDecoration(
                        labelText: isPersian ? 'مبلغ کل خرید' : 'Total Amount',
                        suffixText: currency,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      value: installments,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'نحوه تسویه / تعداد اقساط' : 'Installment Plan',
                      ),
                      dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      items: [
                        DropdownMenuItem(value: 1, child: Text(isPersian ? 'تک‌قسط (تسویه سر ماه)' : 'Single monthly statement')),
                        DropdownMenuItem(value: 4, child: Text(isPersian ? '۴ قسطه (BNPL)' : '4 Installments (BNPL)')),
                        DropdownMenuItem(value: 6, child: Text(isPersian ? '۶ قسطه' : '6 Installments')),
                        DropdownMenuItem(value: 12, child: Text(isPersian ? '۱۲ قسطه' : '12 Installments')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setSheetState(() {
                            installments = v;
                            payFirstNow = v > 1;
                          });
                        }
                      },
                    ),
                    if (installments > 1 && provider.accounts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          isPersian ? 'کسر قسط اول در لحظه خرید از کارت بانکی' : 'Pay 1st installment upfront',
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: payFirstNow,
                        activeColor: Color(wallet.colorValue),
                        onChanged: (v) => setSheetState(() => payFirstNow = v),
                      ),
                      if (payFirstNow)
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: selectedBankId,
                          decoration: InputDecoration(
                            labelText: isPersian ? 'کارت بانکی پرداخت قسط اول' : 'Bank Account for 1st Installment',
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
                    if (expenseCategories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: selectedCatId,
                        decoration: InputDecoration(
                          labelText: isPersian ? 'دسته‌بندی هزینه' : 'Category',
                        ),
                        dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        items: expenseCategories.map((c) {
                          return DropdownMenuItem(value: c.id, child: Text(c.name));
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setSheetState(() => selectedCatId = v);
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDialog<DateTime>(
                          context: context,
                          builder: (_) => AppJalaliDatePickerDialog(
                            initialDate: selectedPurchaseDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          ),
                        );
                        if (picked != null) {
                          setSheetState(() => selectedPurchaseDate = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.event_rounded, size: 18, color: Color(wallet.colorValue)),
                            const SizedBox(width: 10),
                            Text(
                              '${isPersian ? 'زمان خرید:' : 'Purchase Date:'} ${JalaliDate.fromDateTime(selectedPurchaseDate).formatShort()}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.edit_calendar_rounded,
                              size: 16,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(wallet.colorValue),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        final amount = CurrencyFormatter.parseAmount(amountCtrl.text);
                        if (title.isEmpty || amount <= 0) return;

                        final hasUpfront = installments > 1 && payFirstNow && selectedBankId.isNotEmpty;
                        final creditAdded = hasUpfront ? (amount - (amount / installments)) : amount;
                        if (creditAdded > wallet.availableCredit) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isPersian
                                    ? 'مبلغ تعهد بیشتر از اعتبار آزاد (${CurrencyFormatter.formatAmount(wallet.availableCredit, currency: currency, usePersianDigits: true)}) است'
                                    : 'Amount exceeds available credit',
                              ),
                            ),
                          );
                          return;
                        }

                        provider.recordCreditPurchase(
                          walletId: wallet.id,
                          title: title,
                          totalAmount: amount,
                          installmentsCount: installments,
                          categoryId: selectedCatId,
                          firstInstallmentBankAccountId: hasUpfront ? selectedBankId : null,
                          date: selectedPurchaseDate,
                        );
                        Navigator.of(ctx).pop();
                      },
                      child: Text(isPersian ? 'ثبت خرید اعتباری' : 'Record Credit Purchase'),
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

  void _showPlanScheduleSheet(
    BuildContext context,
    CreditWalletModel wallet,
    CreditPurchasePlan initialPlan,
  ) {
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
            final liveWallet = provider.creditWallets.firstWhere(
              (w) => w.id == wallet.id,
              orElse: () => wallet,
            );
            final livePlan = provider.creditPlans.firstWhere(
              (p) => p.id == initialPlan.id,
              orElse: () => initialPlan,
            );
            final brandColor = Color(liveWallet.colorValue);

            return SafeArea(
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.7,
                minChildSize: 0.45,
                maxChildSize: 0.92,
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
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${livePlan.title} (${liveWallet.name})',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    isPersian
                                        ? 'زمان خرید: ${JalaliDate.fromDateTime(livePlan.createdAt).formatShort()} • ${CurrencyFormatter.formatDigits(livePlan.paidInstallments, usePersianDigits: true)} از ${CurrencyFormatter.formatDigits(livePlan.totalInstallments, usePersianDigits: true)} قسط پرداخت‌شده'
                                        : 'Purchased: ${JalaliDate.fromDateTime(livePlan.createdAt).formatShort()} • ${livePlan.paidInstallments}/${livePlan.totalInstallments} paid',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${isPersian ? 'هر قسط:' : 'Installment:'} ${CurrencyFormatter.formatAmount(livePlan.installmentAmount, currency: currency, usePersianDigits: isPersian)}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${isPersian ? 'مانده:' : 'Left:'} ${CurrencyFormatter.formatAmount(livePlan.remainingAmount, currency: currency, usePersianDigits: isPersian)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: livePlan.isFullyPaid ? AppColors.emerald : AppColors.coral,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount: livePlan.totalInstallments,
                            separatorBuilder: (_, __) => Divider(
                              color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder.withOpacity(0.6),
                            ),
                            itemBuilder: (_, idx) {
                              final installmentNum = idx + 1;
                              final isPaid = installmentNum <= livePlan.paidInstallments;
                              final isCurrent = installmentNum == livePlan.paidInstallments + 1;
                              final dueDate = idx == 0 && livePlan.totalInstallments > 1
                                  ? livePlan.createdAt
                                  : liveWallet.computeNextDueDate(
                                      livePlan.createdAt,
                                      monthOffset: livePlan.totalInstallments > 1 ? idx : 1,
                                    );
                              final dueJ = JalaliDate.fromDateTime(dueDate).formatShort();

                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  final nextPaid = isPaid ? installmentNum - 1 : installmentNum;
                                  provider.setCreditPlanPaidInstallments(livePlan.id, nextPaid);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: isPaid
                                              ? AppColors.emerald.withOpacity(0.16)
                                              : (isCurrent
                                                  ? brandColor.withOpacity(0.16)
                                                  : (isDark ? AppColors.darkElevated : AppColors.lightElevated)),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isPaid
                                                ? AppColors.emerald
                                                : (isCurrent
                                                    ? brandColor
                                                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: isPaid
                                            ? const Icon(Icons.check_rounded, size: 18, color: AppColors.emerald)
                                            : Text(
                                                CurrencyFormatter.formatDigits(installmentNum, usePersianDigits: isPersian),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: isCurrent ? brandColor : null,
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
                                                  ? 'قسط ${CurrencyFormatter.formatDigits(installmentNum, usePersianDigits: true)}'
                                                  : 'Installment $installmentNum',
                                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                            ),
                                            Text(
                                              dueJ,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            CurrencyFormatter.formatAmount(
                                              livePlan.installmentAmount,
                                              currency: currency,
                                              usePersianDigits: isPersian,
                                            ),
                                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                          ),
                                          Text(
                                            isPaid
                                                ? (isPersian ? 'پرداخت‌شده' : 'Paid')
                                                : (isCurrent
                                                    ? (isPersian ? 'سررسید جاری' : 'Current Due')
                                                    : (isPersian ? 'در انتظار' : 'Upcoming')),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: isPaid
                                                  ? AppColors.emerald
                                                  : (isCurrent
                                                      ? brandColor
                                                      : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight)),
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
                        if (!livePlan.isFullyPaid) ...[
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emerald,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _showSettleSheet(context, wallet: liveWallet, plan: livePlan);
                            },
                            icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                            label: Text(
                              isPersian ? 'پرداخت قسط بعدی از کارت بانکی' : 'Pay Next Installment from Bank',
                            ),
                          ),
                        ],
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

  void _showSettleSheet(
    BuildContext context, {
    required CreditWalletModel wallet,
    CreditPurchasePlan? plan,
  }) {
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    if (provider.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPersian ? 'ابتدا یک حساب بانکی برای تسویه ثبت کنید' : 'Add a bank account first to settle',
          ),
        ),
      );
      return;
    }

    String selectedBankId = provider.accounts.first.id;
    final defaultAmount = plan != null ? plan.installmentAmount : wallet.usedCredit;
    final amountCtrl = TextEditingController(
      text: CurrencyFormatter.formatNumber(defaultAmount),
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      plan != null
                          ? (isPersian ? 'تسویه / پرداخت قسط: ${plan.title}' : 'Settle Plan: ${plan.title}')
                          : (isPersian ? 'تسویه بدهی ${wallet.name}' : 'Settle ${wallet.name}'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isPersian
                          ? 'کل بدهی فعلی کیف پول: ${CurrencyFormatter.formatAmount(wallet.usedCredit, currency: currency, usePersianDigits: true)}'
                          : 'Total wallet debt: ${CurrencyFormatter.formatAmount(wallet.usedCredit, currency: currency, usePersianDigits: false)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [ThousandsSeparatorInputFormatter()],
                      decoration: InputDecoration(
                        labelText: isPersian ? 'مبلغ تسویه (قابل تغییر به مقدار دلخواه)' : 'Settlement Amount (Custom)',
                        suffixText: currency,
                        prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (plan != null) ...[
                          ActionChip(
                            label: Text(
                              isPersian ? 'مبلغ ۱ قسط' : '1 Installment',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () {
                              amountCtrl.text = CurrencyFormatter.formatNumber(plan.installmentAmount);
                            },
                          ),
                          ActionChip(
                            label: Text(
                              isPersian ? 'مانده این خرید' : 'Remaining Plan',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () {
                              amountCtrl.text = CurrencyFormatter.formatNumber(plan.remainingAmount);
                            },
                          ),
                        ] else ...[
                          ActionChip(
                            label: Text(
                              isPersian ? 'کل بدهی' : 'Full Debt',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () {
                              amountCtrl.text = CurrencyFormatter.formatNumber(wallet.usedCredit);
                            },
                          ),
                          ActionChip(
                            label: Text(
                              isPersian ? 'نصف بدهی' : 'Half Debt',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () {
                              amountCtrl.text = CurrencyFormatter.formatNumber(wallet.usedCredit / 2);
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: selectedBankId,
                      decoration: InputDecoration(
                        labelText: isPersian ? 'کسر از حساب بانکی' : 'Pay From Bank Account',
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
                        final customAmount = CurrencyFormatter.parseAmount(amountCtrl.text);
                        if (customAmount <= 0) return;

                        if (plan == null && customAmount >= wallet.usedCredit - 0.01) {
                          provider.settleFullWalletStatement(
                            walletId: wallet.id,
                            fromBankAccountId: selectedBankId,
                          );
                        } else {
                          provider.settleCreditInstallment(
                            walletId: wallet.id,
                            planId: plan?.id,
                            amount: customAmount,
                            fromBankAccountId: selectedBankId,
                          );
                        }
                        Navigator.of(ctx).pop();
                      },
                      child: Text(isPersian ? 'تأیید و آزادسازی اعتبار' : 'Confirm & Free Credit'),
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;
    final wallets = provider.creditWallets;
    final plans = provider.creditPlans;

    return Scaffold(
      appBar: AppBar(
        title: Text(isPersian ? 'کیف پول‌های اعتباری (BNPL)' : 'Credit Wallets (BNPL)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_card_rounded, color: AppColors.gold),
            onPressed: () => _showWalletDialog(context),
            tooltip: isPersian ? 'افزودن کیف پول اعتباری' : 'Add Credit Wallet',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Portfolio Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPersian ? 'خلاصه اعتبارات و خریدهای اقساطی' : 'Credit Portfolio Summary',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _kpi(
                        label: isPersian ? 'کل بدهی فعلی' : 'Used Credit',
                        value: CurrencyFormatter.formatAmount(provider.totalCreditUsed, currency: currency, usePersianDigits: isPersian),
                        color: AppColors.coral,
                      ),
                    ),
                    Expanded(
                      child: _kpi(
                        label: isPersian ? 'اعتبار قابل استفاده' : 'Available',
                        value: CurrencyFormatter.formatAmount(provider.totalAvailableCredit, currency: currency, usePersianDigits: isPersian),
                        color: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (wallets.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                children: [
                  Icon(Icons.credit_score_rounded, size: 48, color: AppColors.gold.withOpacity(0.8)),
                  const SizedBox(height: 12),
                  Text(
                    isPersian
                        ? 'هنوز کیف پول اعتباری ثبت نشده است'
                        : 'No credit wallets added yet',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPersian
                        ? 'اسنپ‌پی، دیجی‌پی، ترب‌پی، تپسی یا تارا را اضافه کنید تا سقف اعتبار، اقساط ۴ماهه و سررسیدها بدون اشتباه در موجودی نقد مدیریت شوند.'
                        : 'Add SnappPay, DigiPay, TorobPay or Tapsi to track credit limits and installments cleanly.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showWalletDialog(context),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(isPersian ? 'افزودن اولین کیف پول اعتباری' : 'Add First Credit Wallet'),
                  ),
                ],
              ),
            )
          else
            ...wallets.map((w) {
              final walletPlans = plans.where((p) => p.walletId == w.id).toList()
                ..sort((a, b) => a.isFullyPaid == b.isFullyPaid ? 0 : (a.isFullyPaid ? 1 : -1));
              final brandColor = Color(w.colorValue);
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: brandColor.withOpacity(0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: brandColor.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.credit_score_rounded, color: brandColor, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.name,
                                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                '${w.brand.nameFor(isPersian)} • ${w.billingRuleLabel(isPersian)}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'edit') _showWalletDialog(context, existing: w);
                            if (val == 'delete') provider.deleteCreditWallet(w.id);
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'edit', child: Text(isPersian ? 'ویرایش' : 'Edit')),
                            PopupMenuItem(value: 'delete', child: Text(isPersian ? 'حذف' : 'Delete')),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: w.utilizationRatio,
                        minHeight: 8,
                        backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(brandColor),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${isPersian ? 'بدهی:' : 'Used:'} ${CurrencyFormatter.formatAmount(w.usedCredit, currency: currency, usePersianDigits: isPersian)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.coral),
                        ),
                        Text(
                          '${isPersian ? 'آزاد:' : 'Free:'} ${CurrencyFormatter.formatAmount(w.availableCredit, currency: currency, usePersianDigits: isPersian)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.emerald),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showRecordPurchaseSheet(context, w),
                            icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                            label: Text(isPersian ? 'ثبت خرید' : 'Purchase', style: const TextStyle(fontSize: 12.5)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: w.usedCredit > 0 ? brandColor : Colors.grey,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: w.usedCredit > 0
                                ? () => _showSettleSheet(context, wallet: w)
                                : null,
                            icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                            label: Text(isPersian ? 'تسویه کامل' : 'Settle All', style: const TextStyle(fontSize: 12.5)),
                          ),
                        ),
                      ],
                    ),
                    if (walletPlans.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                      const SizedBox(height: 10),
                      Text(
                        isPersian ? 'اقساط و خریدهای باز:' : 'Active Installment Plans:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...walletPlans.map((p) {
                        final createdJ = JalaliDate.fromDateTime(p.createdAt).formatShort();
                        final dueJ = JalaliDate.fromDateTime(p.nextDueDate).formatShort();
                        final overdue = p.isOverdue();
                        return InkWell(
                          onTap: () => _showPlanScheduleSheet(context, w, p),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: overdue
                                  ? Border.all(color: AppColors.coral)
                                  : (p.isFullyPaid ? Border.all(color: AppColors.emerald.withOpacity(0.4)) : null),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 2),
                                      Text(
                                        p.isFullyPaid
                                            ? (isPersian ? 'خرید: $createdJ • تسویه‌شده (${CurrencyFormatter.formatDigits(p.totalInstallments, usePersianDigits: true)} از ${CurrencyFormatter.formatDigits(p.totalInstallments, usePersianDigits: true)})' : 'Purchased: $createdJ • Completed')
                                            : (isPersian
                                                ? 'خرید: $createdJ • قسط ${CurrencyFormatter.formatDigits(p.paidInstallments + 1, usePersianDigits: true)} از ${CurrencyFormatter.formatDigits(p.totalInstallments, usePersianDigits: true)} • سررسید: $dueJ'
                                                : 'Purchased: $createdJ • ${p.paidInstallments + 1}/${p.totalInstallments} • Due: $dueJ'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: p.isFullyPaid
                                              ? AppColors.emerald
                                              : (overdue
                                                  ? AppColors.coral
                                                  : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _showPlanScheduleSheet(context, w, p),
                                  child: Text(isPersian ? 'لیست اقساط' : 'Schedule'),
                                ),
                                if (!p.isFullyPaid)
                                  TextButton(
                                    onPressed: () => _showSettleSheet(context, wallet: w, plan: p),
                                    child: Text(isPersian ? 'پرداخت' : 'Pay'),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _kpi({required String label, required String value, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
