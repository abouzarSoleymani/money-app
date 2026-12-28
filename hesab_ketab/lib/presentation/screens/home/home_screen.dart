import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/financial_math.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/utils/iranian_bank_utils.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/person_model.dart';
import '../../../data/models/asset_model.dart';
import '../../../data/models/goal_model.dart';
import '../../../providers/app_provider.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/monthly_breakdown_sheet.dart';
import '../../widgets/bottom_sheets/new_transaction_sheet.dart';
import '../../widgets/bottom_sheets/new_account_sheet.dart';
import '../../widgets/bottom_sheets/set_monthly_budget_sheet.dart';
import '../../widgets/bottom_sheets/add_contact_debt_sheet.dart';
import '../../widgets/bottom_sheets/add_asset_sheet.dart';
import '../../widgets/bottom_sheets/new_savings_goal_sheet.dart';
import '../loans/loans_screen.dart';
import '../credit/credit_wallets_screen.dart';
import '../commitments/commitments_screen.dart';
import '../debt_planner/debt_planner_screen.dart';
import '../books/books_screen.dart';
import '../recurring/recurring_rules_screen.dart';

class HomeScreen extends StatelessWidget {
  final Function(int tabIndex) onNavigateTab;

  const HomeScreen({
    super.key,
    required this.onNavigateTab,
  });

  void _openNewTransactionSheet(BuildContext context, TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => NewTransactionSheet(initialType: type),
    );
  }

  void _openNewAccountSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const NewAccountSheet(),
    );
  }

  void _showAccountActions(BuildContext context, AccountModel acc) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Color(acc.colorValue),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        acc.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatAmount(
                        acc.balance,
                        currency: context.read<AppProvider>().currencyName,
                        usePersianDigits: isPersian,
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(acc.colorValue),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (acc.bankName != null && acc.bankName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      acc.bankName!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                if (acc.cardNumber != null && acc.cardNumber!.isNotEmpty)
                  _buildCopyableAccountField(
                    context: context,
                    isDark: isDark,
                    isPersian: isPersian,
                    icon: Icons.credit_card_rounded,
                    label: l10n.cardNumber,
                    value: IranianBankUtils.formatCardNumber(acc.cardNumber!),
                    rawCopyValue: IranianBankUtils.normalizeCardNumber(acc.cardNumber!),
                  ),
                if (acc.accountNumber != null && acc.accountNumber!.isNotEmpty)
                  _buildCopyableAccountField(
                    context: context,
                    isDark: isDark,
                    isPersian: isPersian,
                    icon: Icons.numbers_rounded,
                    label: isPersian ? 'شماره حساب' : 'Account Number',
                    value: acc.accountNumber!,
                    rawCopyValue: acc.accountNumber!,
                  ),
                if (acc.iban != null && acc.iban!.isNotEmpty)
                  _buildCopyableAccountField(
                    context: context,
                    isDark: isDark,
                    isPersian: isPersian,
                    icon: Icons.account_balance_rounded,
                    label: isPersian ? 'شماره شبا' : 'IBAN / Sheba',
                    value: IranianBankUtils.formatIban(acc.iban!),
                    rawCopyValue: IranianBankUtils.normalizeIban(acc.iban!),
                  ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: AppColors.cyan),
                  title: Text(l10n.editAccount),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showEditAccountDialog(context, acc);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                  title: Text(l10n.deleteAccount, style: const TextStyle(color: AppColors.coral)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeleteAccount(context, acc);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditAccountDialog(BuildContext context, AccountModel acc) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    final provider = context.read<AppProvider>();
    
    final currency = provider.currencyName;
    final nameCtrl = TextEditingController(text: acc.name);
    final balanceCtrl = TextEditingController(text: CurrencyFormatter.formatNumber(acc.balance, usePersianDigits: isPersian));
    final bankCtrl = TextEditingController(text: acc.bankName ?? '');
    final cardCtrl = TextEditingController(text: IranianBankUtils.formatCardNumber(acc.cardNumber));
    final accountNumCtrl = TextEditingController(text: acc.accountNumber ?? '');
    final ibanCtrl = TextEditingController(text: IranianBankUtils.formatIban(acc.iban));
    int selectedColor = acc.colorValue;
    bool includeInTotal = acc.includeInTotal;
    IranianBankInfo? detectedBank = IranianBankUtils.detectBank(
      cardNumber: acc.cardNumber,
      iban: acc.iban,
      bankName: acc.bankName,
    );
    bool bankNameManuallyEdited = acc.bankName != null && acc.bankName!.isNotEmpty;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setState) {
            void syncDetected() {
              final detected = IranianBankUtils.detectBank(
                cardNumber: cardCtrl.text,
                iban: ibanCtrl.text,
              );
              setState(() {
                detectedBank = detected;
                if (detected != null) {
                  if (!bankNameManuallyEdited || bankCtrl.text.trim().isEmpty) {
                    bankCtrl.text = detected.localizedName(isPersian);
                  }
                  selectedColor = detected.primaryColor.value;
                }
              });
            }

            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(l10n.editAccount, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(labelText: l10n.bankAccountName),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: balanceCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [ThousandsSeparatorInputFormatter()],
                      decoration: InputDecoration(labelText: '${l10n.initialBalance} ($currency)'),
                    ),
                    if (acc.type == AccountType.bankCard) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: cardCtrl,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        inputFormatters: const [IranianCardNumberFormatter()],
                        onChanged: (_) => syncDetected(),
                        decoration: InputDecoration(
                          labelText: l10n.cardOptional,
                          hintText: '6037 9974 1234 5678',
                        ),
                      ),
                      if (detectedBank != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [detectedBank!.primaryColor, detectedBank!.secondaryColor],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  detectedBank!.localizedName(isPersian),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: bankCtrl,
                        onChanged: (v) => bankNameManuallyEdited = v.trim().isNotEmpty,
                        decoration: InputDecoration(labelText: l10n.bankNameOptional),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: accountNumCtrl,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: isPersian ? 'شماره حساب (اختیاری)' : 'Account Number (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: ibanCtrl,
                        textDirection: TextDirection.ltr,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: const [IranianIbanFormatter()],
                        onChanged: (_) => syncDetected(),
                        decoration: InputDecoration(
                          labelText: isPersian ? 'شماره شبا (اختیاری)' : 'IBAN / Sheba (optional)',
                          hintText: 'IR00 0000 0000 0000 0000 0000 00',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: Text(l10n.includeInTotalBalance, style: const TextStyle(fontSize: 13)),
                      value: includeInTotal,
                      activeColor: AppColors.emerald,
                      onChanged: (val) => setState(() => includeInTotal = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isNotEmpty) {
                      final normalizedCard = IranianBankUtils.normalizeCardNumber(cardCtrl.text);
                      final normalizedIban = IranianBankUtils.normalizeIban(ibanCtrl.text);
                      if (acc.type == AccountType.bankCard) {
                        if (!IranianBankUtils.isValidCardNumber(normalizedCard)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isPersian ? 'شماره کارت باید ۱۶ رقم باشد' : 'Card number must be 16 digits'),
                              backgroundColor: AppColors.coral,
                            ),
                          );
                          return;
                        }
                        if (!IranianBankUtils.isValidIban(normalizedIban)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isPersian ? 'شماره شبا باید با IR شروع شود و ۲۴ رقم داشته باشد' : 'IBAN must start with IR followed by 24 digits'),
                              backgroundColor: AppColors.coral,
                            ),
                          );
                          return;
                        }
                      }
                      final updated = acc.copyWith(
                        name: nameCtrl.text.trim(),
                        balance: CurrencyFormatter.parseAmount(balanceCtrl.text),
                        bankName: bankCtrl.text.trim().isNotEmpty ? bankCtrl.text.trim() : null,
                        cardNumber: normalizedCard.isNotEmpty ? normalizedCard : null,
                        accountNumber: accountNumCtrl.text.trim().isNotEmpty ? accountNumCtrl.text.trim() : null,
                        iban: normalizedIban.isNotEmpty ? normalizedIban : null,
                        includeInTotal: includeInTotal,
                        colorValue: selectedColor,
                      );
                      context.read<AppProvider>().updateAccount(updated);
                      Navigator.pop(dialogCtx);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
                  child: Text(l10n.saveChanges),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteAccount(BuildContext context, AccountModel acc) {
    final l10n = context.l10n;
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.deleteAccount),
          content: Text(l10n.deleteAccountConfirmWithName(acc.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().deleteAccount(acc.id);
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

  void _showPersonActions(BuildContext context, PersonModel p) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    final provider = context.read<AppProvider>();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;
    final isOwed = p.owesMe;
    final isIowe = p.iOweThem;
    final Color badgeColor = isOwed
        ? AppColors.emerald
        : (isIowe ? AppColors.coral : Colors.grey);

    final formattedDebt = CurrencyFormatter.formatAmount(p.debtBalance.abs(), currency: currency, usePersianDigits: isPersian);
    final statusText = isOwed
        ? '${l10n.owesMe} ($formattedDebt)'
        : (isIowe
            ? '${l10n.debt} ($formattedDebt)'
            : l10n.settledZeroBalance);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: badgeColor.withOpacity(0.2),
                      child: Text(
                        p.name.isNotEmpty ? p.name.substring(0, 1) : '?',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: badgeColor),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: badgeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (p.phoneNumber != null && p.phoneNumber!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.phoneLabel} ${p.phoneNumber}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: AppColors.violet),
                  title: Text(l10n.editContactAction),
                  onTap: () {
                    Navigator.pop(ctx);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                      builder: (_) => AddContactDebtSheet(existingPerson: p),
                    );
                  },
                ),
                if (p.debtBalance != 0)
                  ListTile(
                    leading: const Icon(Icons.check_circle_outline_rounded, color: AppColors.emerald),
                    title: Text(l10n.settleDebtAction),
                    onTap: () {
                      Navigator.pop(ctx);
                      _confirmSettlePersonDebt(context, p);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                  title: Text(l10n.deleteContactAction, style: const TextStyle(color: AppColors.coral)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeletePerson(context, p);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmSettlePersonDebt(BuildContext context, PersonModel p) {
    final l10n = context.l10n;
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.settleDebtAction),
          content: Text(l10n.settlePersonConfirm(p.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().settlePersonDebt(p.id);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
              child: Text(l10n.confirm),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeletePerson(BuildContext context, PersonModel p) {
    final l10n = context.l10n;
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.deleteContactAction),
          content: Text(l10n.deletePersonConfirm(p.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().deletePerson(p.id);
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

  void _showAssetActions(BuildContext context, AssetModel a) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    final provider = context.read<AppProvider>();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.diamond_rounded, color: AppColors.gold, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${CurrencyFormatter.formatNumber(a.quantity, usePersianDigits: isPersian)} ${a.typeNameFa} • ${CurrencyFormatter.formatAmount(a.totalCurrentValue, currency: currency, usePersianDigits: isPersian)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: AppColors.gold),
                  title: Text(l10n.editAssetAction),
                  onTap: () {
                    Navigator.pop(ctx);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                      builder: (_) => AddAssetSheet(existingAsset: a),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                  title: Text(l10n.deleteAssetAction, style: const TextStyle(color: AppColors.coral)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeleteAsset(context, a);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteAsset(BuildContext context, AssetModel a) {
    final l10n = context.l10n;
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.deleteAssetAction),
          content: Text(l10n.deleteAssetConfirm(a.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().deleteAsset(a.id);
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

  void _showGoalActions(BuildContext context, GoalModel g) {
    final l10n = context.l10n;
    final provider = context.read<AppProvider>();
    final isPersian = provider.isPersian;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(g.colorValue).withOpacity(0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(IconHelper.getIcon(g.iconCodePoint), color: Color(g.colorValue), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${CurrencyFormatter.formatAmount(g.currentAmount, currency: currency, usePersianDigits: isPersian)} / ${CurrencyFormatter.formatAmount(g.targetAmount, currency: currency, usePersianDigits: isPersian)} (${(g.progressRatio * 100).toStringAsFixed(0)}%)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(g.colorValue),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.add_circle_outline_rounded, color: AppColors.emerald),
                  title: Text(l10n.depositToGoalAction),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showDepositToGoalDialog(context, g);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: AppColors.cyan),
                  title: Text(l10n.editGoalAction),
                  onTap: () {
                    Navigator.pop(ctx);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                      builder: (_) => NewSavingsGoalSheet(existingGoal: g),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                  title: Text(l10n.deleteGoalAction, style: const TextStyle(color: AppColors.coral)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeleteGoal(context, g);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDepositToGoalDialog(BuildContext context, GoalModel g) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    final provider = context.read<AppProvider>();
    
    final currency = provider.currencyName;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final depositCtrl = TextEditingController();
    String? selectedAccId;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setState) {
            final accounts = context.watch<AppProvider>().accounts;
            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(l10n.depositToGoalAction, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${l10n.goalPrefix} ${g.title}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: depositCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    decoration: InputDecoration(
                      labelText: l10n.amount,
                      suffixText: currency,
                      prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedAccId,
                    decoration: InputDecoration(
                      labelText: l10n.sourceAccount,
                      prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                    ),
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.withoutAccountDeduction),
                      ),
                      ...accounts.map((a) => DropdownMenuItem(
                        value: a.id,
                        child: Text('${a.name} (${CurrencyFormatter.formatAmount(a.balance, currency: currency, usePersianDigits: isPersian)})'),
                      )),
                    ],
                    onChanged: (val) => setState(() => selectedAccId = val),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    final amount = CurrencyFormatter.parseAmount(depositCtrl.text);
                    if (amount > 0) {
                      context.read<AppProvider>().depositToGoal(g.id, amount, accountId: selectedAccId);
                      Navigator.pop(dialogCtx);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
                  child: Text(l10n.confirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteGoal(BuildContext context, GoalModel g) {
    final l10n = context.l10n;
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.deleteGoalAction),
          content: Text(l10n.deleteGoalConfirm(g.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().deleteGoal(g.id);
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<AppProvider>();
    final isPersian = provider.isPersian;
    
    final currency = provider.currencyName;
    final forecast = provider.monthEndForecast;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Multi-Book Selector & Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Active Book Pill Selector
                    PopupMenuButton<String>(
                      initialValue: provider.activeBookId,
                      onSelected: (bookId) {
                        if (bookId == '__manage__') {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BooksScreen()),
                          );
                        } else if (bookId == '__add__') {
                          _showAddBookDialog(context);
                        } else {
                          provider.switchBook(bookId);
                        }
                      },
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      itemBuilder: (context) {
                        return [
                          ...provider.books.map((b) {
                            final isSel = b.id == provider.activeBookId;
                            return PopupMenuItem(
                              value: b.id,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.auto_stories_rounded,
                                    size: 18,
                                    color: isSel ? AppColors.emerald : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    b.name,
                                    style: TextStyle(
                                      fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                      color: isSel ? AppColors.emerald : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: '__add__',
                            child: Row(
                              children: [
                                const Icon(Icons.add_rounded, size: 18, color: AppColors.emerald),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.createNewBook,
                                  style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: '__manage__',
                            child: Row(
                              children: [
                                Icon(Icons.settings_outlined, size: 18, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                const SizedBox(width: 8),
                                Text(l10n.manageAllBooks),
                              ],
                            ),
                          ),
                        ];
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_stories_rounded, size: 18, color: AppColors.emerald),
                            const SizedBox(width: 8),
                            Text(
                              provider.activeBook.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Actions: Theme toggle & Books Screen shortcut
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => provider.toggleTheme(),
                          icon: Icon(
                            provider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            size: 22,
                          ),
                          tooltip: l10n.toggleTheme,
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const BooksScreen()),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                              shape: BoxShape.circle,
                              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            ),
                            child: Icon(
                              Icons.book_outlined,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Master Liquid Balance Card
                BalanceCard(
                  onDeposit: () => _openNewTransactionSheet(context, TransactionType.income),
                  onWithdraw: () => _openNewTransactionSheet(context, TransactionType.expense),
                  onTransfer: () => _openNewTransactionSheet(context, TransactionType.transfer),
                  onAnalytics: () => onNavigateTab(2), // Go to Reports
                ),
                const SizedBox(height: 22),

                // Accounts & Cards Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.accounts,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    if (provider.accounts.isNotEmpty)
                      Text(
                        '(${CurrencyFormatter.formatDigits(provider.accounts.length, usePersianDigits: isPersian)} ${l10n.accountsCount})',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Accounts List or Zero-Mock Empty State
                if (provider.accounts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.credit_card_off_rounded,
                          size: 34,
                          color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.noAccountsInBook,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _openNewAccountSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(l10n.addNewAccount),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 124,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.accounts.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        if (idx == provider.accounts.length) {
                          // Clean "+ Add Account" Card at the end
                          return InkWell(
                            onTap: () => _openNewAccountSheet(context),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 130,
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_circle_outline_rounded, color: AppColors.emerald, size: 28),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.addAccount,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.emerald,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final acc = provider.accounts[idx];
                        return _buildAccountCard(context, acc, currency, provider.isBalanceHidden, isDark);
                      },
                    ),
                  ),
                const SizedBox(height: 22),

                // Monthly Income & Expense Split Cards (Interactive Drill-down)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => showMonthlyBreakdownSheet(
                          context,
                          isExpense: false,
                          transactions: provider.currentMonthTransactions,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.emerald.withOpacity(0.25)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.emerald.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.arrow_downward_rounded, color: AppColors.emerald, size: 16),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.thisMonthIncome,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_left_rounded,
                                    size: 16,
                                    color: AppColors.emerald.withOpacity(0.7),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                provider.isBalanceHidden
                                    ? '••••'
                                    : CurrencyFormatter.formatAmount(
                                        provider.currentMonthIncome,
                                        currency: currency,
                                        usePersianDigits: isPersian,
                                      ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => showMonthlyBreakdownSheet(
                          context,
                          isExpense: true,
                          transactions: provider.currentMonthTransactions,
                          includePlannedExpenses: true,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.coral.withOpacity(0.25)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.coral.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.arrow_upward_rounded, color: AppColors.coral, size: 16),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.thisMonthExpense,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_left_rounded,
                                    size: 16,
                                    color: AppColors.coral.withOpacity(0.7),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                provider.isBalanceHidden
                                    ? '••••'
                                    : CurrencyFormatter.formatAmount(
                                        provider.currentMonthTotalExpenseWithPlanned,
                                        currency: currency,
                                        usePersianDigits: isPersian,
                                      ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.coral,
                                ),
                              ),
                              if (provider.currentMonthPlannedExpenseTotal > 0 && !provider.isBalanceHidden)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    isPersian
                                        ? '+ ${CurrencyFormatter.formatAmount(provider.currentMonthPlannedExpenseTotal, currency: currency, usePersianDigits: true)} آتی'
                                        : '+ ${CurrencyFormatter.formatAmount(provider.currentMonthPlannedExpenseTotal, currency: currency, usePersianDigits: false)} planned',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Due Planned Expenses Reminder Banner
                if (provider.duePlannedExpenses.isNotEmpty) ...[
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RecurringRulesScreen(initialTabIndex: 0)),
                      );
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.notifications_active_rounded, color: AppColors.gold, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPersian
                                      ? 'یادآور ${CurrencyFormatter.formatDigits(provider.duePlannedExpenses.length, usePersianDigits: true)} خرید / هزینه آتی'
                                      : '${provider.duePlannedExpenses.length} Planned Expense Reminder(s)',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.gold),
                                ),
                                Text(
                                  provider.duePlannedExpenses.map((e) => e.title).take(2).join('، '),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded, color: AppColors.gold),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                if (provider.creditWallets.isNotEmpty) ...[
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreditWalletsScreen()),
                    ),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withOpacity(0.09),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.emerald.withOpacity(0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.credit_score_rounded, color: AppColors.emerald, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPersian ? 'کیف پول‌های اعتباری (BNPL)' : 'Credit Wallets (BNPL)',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.emerald),
                                ),
                                Text(
                                  isPersian
                                      ? 'بدهی: ${CurrencyFormatter.formatAmount(provider.totalCreditUsed, currency: currency, usePersianDigits: true)} • آزاد: ${CurrencyFormatter.formatAmount(provider.totalAvailableCredit, currency: currency, usePersianDigits: true)}'
                                      : 'Used: ${CurrencyFormatter.formatAmount(provider.totalCreditUsed, currency: currency, usePersianDigits: false)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded, color: AppColors.emerald),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                if (provider.commitments.isNotEmpty) ...[
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CommitmentsScreen()),
                    ),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withOpacity(0.09),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cyan.withOpacity(0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.assignment_turned_in_rounded, color: AppColors.cyan, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPersian ? 'اقساط و تعهدات' : 'Installments & Commitments',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.cyan),
                                ),
                                Text(
                                  isPersian
                                      ? 'مانده: ${CurrencyFormatter.formatAmount(provider.totalCommitmentsDebt, currency: currency, usePersianDigits: true)} • پس‌انداز صندوق: ${CurrencyFormatter.formatAmount(provider.totalCommitmentsAsset, currency: currency, usePersianDigits: true)}'
                                      : 'Remaining: ${CurrencyFormatter.formatAmount(provider.totalCommitmentsDebt, currency: currency, usePersianDigits: false)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded, color: AppColors.cyan),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Month-End Forecast Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: forecast.status == ForecastStatus.deficit
                          ? AppColors.coral.withOpacity(0.4)
                          : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (forecast.status == ForecastStatus.deficit
                                  ? AppColors.coral
                                  : AppColors.emerald)
                              .withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          forecast.status == ForecastStatus.deficit
                              ? Icons.warning_amber_rounded
                              : Icons.insights_rounded,
                          color: forecast.status == ForecastStatus.deficit
                              ? AppColors.coral
                              : AppColors.emerald,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.monthEndForecastTitle} (${forecast.status == ForecastStatus.deficit ? l10n.potentialDeficit : l10n.potentialSavings})',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.estimatedNet}: ${CurrencyFormatter.formatAmount(forecast.projectedSavings, currency: currency, usePersianDigits: isPersian)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: forecast.status == ForecastStatus.deficit
                                    ? AppColors.coral
                                    : AppColors.emerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 1. Monthly Budget Widget
                _buildMonthlyBudgetWidget(context, provider, currency, isDark),
                const SizedBox(height: 22),

                // 2. Contacts & Debts Section
                _buildContactsDebtsSection(context, provider, currency, isDark),
                const SizedBox(height: 22),

                // 3. Valuable Assets Section
                _buildAssetsSection(context, provider, currency, isDark),
                const SizedBox(height: 22),

                // 4. Financial Goals Section
                _buildGoalsSection(context, provider, currency, isDark),
                const SizedBox(height: 22),

                // Quick Tools
                Text(
                  l10n.specializedTools,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildToolTile(
                        title: l10n.loansAndInstallments,
                        subtitle: l10n.calcRealApr,
                        icon: Icons.account_balance_outlined,
                        color: AppColors.violet,
                        isDark: isDark,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const LoansScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildToolTile(
                        title: l10n.debtSimulator,
                        subtitle: l10n.snowballAndAvalanche,
                        icon: Icons.snowing,
                        color: AppColors.cyan,
                        isDark: isDark,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const DebtPlannerScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildToolTile(
                  title: isPersian ? 'خریدهای آتی و یادآورها' : 'Planned Expenses & Reminders',
                  subtitle: isPersian
                      ? 'ثبت خرید/هزینه با تاریخ، یادآور و قبوض دوره‌ای'
                      : 'Schedule upcoming purchases, reminders & recurring bills',
                  icon: Icons.event_note_rounded,
                  color: AppColors.gold,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RecurringRulesScreen(initialTabIndex: 0)),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Recent Transactions List Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.latestTransactions,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    TextButton(
                      onPressed: () => onNavigateTab(1), // Go to Transactions Tab
                      child: Text(
                        l10n.viewAll,
                        style: const TextStyle(color: AppColors.emerald, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Recent Transactions Items or Zero-Mock Empty State
                if (provider.transactions.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 32,
                          color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.noTransactionsInBook,
                          style: TextStyle(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...provider.transactions.take(5).map((t) {
                    final cat = provider.getCategoryById(t.categoryId);
                    final isExpense = t.type == TransactionType.expense;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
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
                              cat != null
                                  ? IconHelper.getIcon(cat.iconCodePoint)
                                  : Icons.category_rounded,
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
                                Text(
                                  t.jalaliDate,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${isExpense ? '-' : '+'}${CurrencyFormatter.formatAmount(t.amount, currency: currency, usePersianDigits: isPersian)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isExpense ? AppColors.coral : AppColors.emerald,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopyableAccountField({
    required BuildContext context,
    required bool isDark,
    required bool isPersian,
    required IconData icon,
    required String label,
    required String value,
    required String rawCopyValue,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.emerald),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 2),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      letterSpacing: 0.6,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isPersian ? 'کپی $label' : 'Copy $label',
            icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.emerald),
            visualDensity: VisualDensity.compact,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: rawCopyValue));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isPersian ? '$label کپی شد' : '$label copied'),
                  duration: const Duration(seconds: 2),
                  backgroundColor: AppColors.emerald,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _accountTypeIcon(AccountType type) {
    switch (type) {
      case AccountType.bankCard:
        return Icons.credit_card_rounded;
      case AccountType.cash:
        return Icons.payments_outlined;
      case AccountType.wallet:
        return Icons.account_balance_wallet_outlined;
      case AccountType.gold:
        return Icons.diamond_outlined;
      case AccountType.crypto:
        return Icons.currency_bitcoin_rounded;
      case AccountType.savings:
        return Icons.savings_outlined;
    }
  }

  Widget _buildAccountCard(
    BuildContext context,
    AccountModel acc,
    String currency,
    bool isHidden,
    bool isDark,
  ) {
    final isPersian = context.read<AppProvider>().isPersian;
    final baseColor = Color(acc.colorValue);

    if (acc.type == AccountType.bankCard) {
      final detectedBank = IranianBankUtils.detectBank(
        cardNumber: acc.cardNumber,
        iban: acc.iban,
        bankName: acc.bankName,
      );
      final gradStart = detectedBank?.primaryColor ?? baseColor.withOpacity(isDark ? 0.85 : 0.92);
      final gradEnd = detectedBank?.secondaryColor ?? baseColor.withOpacity(isDark ? 0.55 : 0.72);
      final displayBankTitle = acc.bankName?.isNotEmpty == true
          ? '${acc.name} • ${acc.bankName}'
          : (detectedBank != null ? '${acc.name} • ${detectedBank.localizedName(isPersian)}' : acc.name);

      return InkWell(
        onTap: () => _showAccountActions(context, acc),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 224,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [gradStart, gradEnd],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradStart.withOpacity(0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      displayBankTitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.contactless_rounded, color: Colors.white70, size: 18),
                ],
              ),
              if (acc.cardNumber != null && acc.cardNumber!.isNotEmpty)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    IranianBankUtils.formatCardNumber(acc.cardNumber!),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 1.1,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (acc.iban != null && acc.iban!.isNotEmpty)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    IranianBankUtils.formatIban(acc.iban!),
                    style: const TextStyle(fontSize: 10, color: Colors.white70, letterSpacing: 0.4),
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else if ((acc.cardNumber == null || acc.cardNumber!.isEmpty) &&
                  acc.accountNumber != null &&
                  acc.accountNumber!.isNotEmpty)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    acc.accountNumber!,
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isHidden
                          ? '••••••'
                          : CurrencyFormatter.formatAmount(
                              acc.balance,
                              currency: currency,
                              usePersianDigits: isPersian,
                            ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if ((acc.cardNumber?.isNotEmpty ?? false) ||
                      (acc.accountNumber?.isNotEmpty ?? false) ||
                      (acc.iban?.isNotEmpty ?? false))
                    const Icon(Icons.copy_rounded, size: 14, color: Colors.white70),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: () => _showAccountActions(context, acc),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: baseColor.withOpacity(0.35), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    acc.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(_accountTypeIcon(acc.type), size: 16, color: baseColor),
              ],
            ),
            Text(
              isHidden
                  ? '••••••'
                  : CurrencyFormatter.formatAmount(
                      acc.balance,
                      currency: currency,
                      usePersianDigits: isPersian,
                    ),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: baseColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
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

  Widget _buildMonthlyBudgetWidget(
    BuildContext context,
    AppProvider provider,
    String currency,
    bool isDark,
  ) {
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    if (provider.monthlyBudget <= 0) {
      return InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const SetMonthlyBudgetSheet(),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.gold.withOpacity(0.35),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.speed_rounded, color: AppColors.gold, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.setMonthlyBudget,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.setBudgetCardDesc,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.gold),
            ],
          ),
        ),
      );
    }

    final double spent = provider.currentMonthExpense;
    final double budget = provider.monthlyBudget;
    final double remaining = provider.currentMonthBudgetRemaining;
    final double progress = provider.currentMonthBudgetProgress;
    final bool isOver = spent > budget;
    final Color progressColor = isOver
        ? AppColors.coral
        : (progress > 0.8 ? AppColors.gold : AppColors.emerald);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: progressColor.withOpacity(0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.speed_rounded, color: progressColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.monthlyBudget,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const SetMonthlyBudgetSheet(),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Text(
                        l10n.editBudget,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: progressColor,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.edit_outlined, size: 12, color: progressColor),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${l10n.budgetSpent}: ${CurrencyFormatter.formatAmount(spent, currency: currency, usePersianDigits: isPersian)} (${CurrencyFormatter.formatDigits((progress * 100).toInt(), usePersianDigits: isPersian)}٪)',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                isOver
                    ? '${l10n.budgetExceeded}: ${CurrencyFormatter.formatAmount((spent - budget), currency: currency, usePersianDigits: isPersian)}'
                    : '${l10n.budgetRemaining}: ${CurrencyFormatter.formatAmount(remaining, currency: currency, usePersianDigits: isPersian)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isOver ? AppColors.coral : AppColors.emerald,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactsDebtsSection(
    BuildContext context,
    AppProvider provider,
    String currency,
    bool isDark,
  ) {
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.contactsAndDebts,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const AddContactDebtSheet(),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.violet),
              label: Text(
                l10n.addContact,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.violet),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.people.isEmpty)
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const AddContactDebtSheet(),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.violet.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_add_outlined, color: AppColors.violet, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'برای پیگیری قرض و طلب، شخص اضافه کنید',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.violet),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: provider.people.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final p = provider.people[idx];
                final isOwed = p.owesMe;
                final isIowe = p.iOweThem;
                final Color badgeColor = isOwed
                    ? AppColors.emerald
                    : (isIowe ? AppColors.coral : Colors.grey);

                return InkWell(
                  onTap: () => _showPersonActions(context, p),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 155,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: badgeColor.withOpacity(0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: badgeColor.withOpacity(0.2),
                              child: Text(
                                p.name.isNotEmpty ? p.name.substring(0, 1) : '?',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeColor),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isOwed
                              ? '+${CurrencyFormatter.formatAmount(p.debtBalance, currency: currency, usePersianDigits: isPersian)}'
                              : (isIowe
                                  ? '-${CurrencyFormatter.formatAmount(p.debtBalance.abs(), currency: currency, usePersianDigits: isPersian)}'
                                  : l10n.settled),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: badgeColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildAssetsSection(
    BuildContext context,
    AppProvider provider,
    String currency,
    bool isDark,
  ) {
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.valuableAssets,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const AddAssetSheet(),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.gold),
              label: Text(
                l10n.addAsset,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.assets.isEmpty)
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const AddAssetSheet(),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'طلا، سکه، ملک، ارز نقد یا بیت‌کوین را ثبت کنید',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.gold),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: provider.assets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final a = provider.assets[idx];
                return InkWell(
                  onTap: () => _showAssetActions(context, a),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 165,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.gold.withOpacity(0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.diamond_rounded, size: 16, color: AppColors.gold),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                a.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${CurrencyFormatter.formatNumber(a.quantity, usePersianDigits: isPersian)} ${a.typeNameFa}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.formatAmount(a.totalCurrentValue, currency: currency, usePersianDigits: isPersian),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildGoalsSection(
    BuildContext context,
    AppProvider provider,
    String currency,
    bool isDark,
  ) {
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.financialGoals,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const NewSavingsGoalSheet(),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.emerald),
              label: Text(
                l10n.addGoal,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.emerald),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.goals.isEmpty)
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const NewSavingsGoalSheet(),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.stars_rounded, color: AppColors.emerald, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'برای پس‌انداز و خریدهای آینده، هدف مالی بسازید',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.emerald),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: provider.goals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final g = provider.goals[idx];
                final progress = g.progressRatio;
                return InkWell(
                  onTap: () => _showGoalActions(context, g),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 180,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.emerald.withOpacity(0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.stars_rounded, size: 16, color: AppColors.emerald),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                g.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              CurrencyFormatter.formatAmount(g.currentAmount, currency: currency, usePersianDigits: isPersian),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.emerald),
                            ),
                            Text(
                              '${CurrencyFormatter.formatDigits((progress * 100).toInt(), usePersianDigits: isPersian)}٪',
                              style: TextStyle(fontSize: 10, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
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
    );
  }

  void _showAddBookDialog(BuildContext context) {
    final l10n = context.l10n;
    
    final controller = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.addNewBook, style: const TextStyle(fontSize: 16)),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(labelText: l10n.bookNamePlaceholder),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  context.read<AppProvider>().addBook(controller.text.trim());
                  Navigator.of(ctx).pop();
                }
              },
              child: Text(l10n.create),
            ),
          ],
        );
      },
    );
  }
}
