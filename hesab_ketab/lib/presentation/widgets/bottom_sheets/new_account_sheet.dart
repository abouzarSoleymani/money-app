import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/iranian_bank_utils.dart';
import '../../../data/models/account_model.dart';
import '../../../providers/app_provider.dart';

class NewAccountSheet extends StatefulWidget {
  const NewAccountSheet({super.key});

  @override
  State<NewAccountSheet> createState() => _NewAccountSheetState();
}

class _NewAccountSheetState extends State<NewAccountSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _ibanController = TextEditingController();

  AccountType _selectedType = AccountType.bankCard;
  int _selectedColorValue = AppColors.entityColors[0].value;
  bool _includeInTotal = true;
  bool _isNegativeBalance = false;
  IranianBankInfo? _detectedBank;
  bool _bankNameManuallyEdited = false;
  bool _colorManuallySelected = false;

  void _syncDetectedBank(bool isPersian) {
    final detected = IranianBankUtils.detectBank(
      cardNumber: _cardNumberController.text,
      iban: _ibanController.text,
    );
    setState(() {
      _detectedBank = detected;
      if (detected != null) {
        if (!_bankNameManuallyEdited) {
          _bankNameController.text = detected.localizedName(isPersian);
        }
        if (!_colorManuallySelected) {
          _selectedColorValue = detected.primaryColor.value;
        }
      } else if (!_bankNameManuallyEdited) {
        _bankNameController.clear();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _bankNameController.dispose();
    _cardNumberController.dispose();
    _accountNumberController.dispose();
    _ibanController.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    final provider = context.read<AppProvider>();
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.enterAccountNamePrompt), backgroundColor: AppColors.coral),
      );
      return;
    }

    final isDuplicate = provider.accounts.any((a) => a.name.trim().toLowerCase() == name.toLowerCase());
    if (isDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.isPersian ? 'حسابی با این نام قبلاً ثبت شده است' : 'An account with this name already exists'),
          backgroundColor: AppColors.coral,
        ),
      );
      return;
    }

    final normalizedCard = IranianBankUtils.normalizeCardNumber(_cardNumberController.text);
    final normalizedIban = IranianBankUtils.normalizeIban(_ibanController.text);

    if (_selectedType == AccountType.bankCard) {
      if (!IranianBankUtils.isValidCardNumber(normalizedCard)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.isPersian ? 'شماره کارت باید ۱۶ رقم باشد' : 'Card number must be 16 digits'),
            backgroundColor: AppColors.coral,
          ),
        );
        return;
      }
      if (!IranianBankUtils.isValidIban(normalizedIban)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.isPersian ? 'شماره شبا باید با IR شروع شود و ۲۴ رقم داشته باشد' : 'IBAN must start with IR followed by 24 digits'),
            backgroundColor: AppColors.coral,
          ),
        );
        return;
      }
    }

    final rawBalance = CurrencyFormatter.parseAmount(_balanceController.text);
    final balance = _isNegativeBalance ? -rawBalance.abs() : rawBalance;

    final newAccount = AccountModel(
      id: 'acc_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      type: _selectedType,
      balance: balance,
      currency: provider.currency,
      colorValue: _selectedColorValue,
      bankName: _bankNameController.text.trim().isNotEmpty ? _bankNameController.text.trim() : null,
      cardNumber: normalizedCard.isNotEmpty ? normalizedCard : null,
      accountNumber: _accountNumberController.text.trim().isNotEmpty ? _accountNumberController.text.trim() : null,
      iban: normalizedIban.isNotEmpty ? normalizedIban : null,
      includeInTotal: _includeInTotal,
      bookId: provider.activeBookId,
    );

    await provider.addAccount(newAccount);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.accountCreatedSuccess)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final currency = provider.currencyName;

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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.account_balance_rounded, color: AppColors.emerald, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.newAccountSheetTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Account Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.accountNameLabel,
                prefixIcon: const Icon(Icons.label_outline_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            // Account Type Selector
            DropdownButtonFormField<AccountType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: l10n.accountTypeLabel,
                prefixIcon: const Icon(Icons.category_outlined, size: 20),
              ),
              dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              items: [
                DropdownMenuItem(value: AccountType.bankCard, child: Text(l10n.typeBankCard)),
                DropdownMenuItem(value: AccountType.cash, child: Text(l10n.typeCash)),
                DropdownMenuItem(value: AccountType.wallet, child: Text(l10n.typeWallet)),
                DropdownMenuItem(value: AccountType.gold, child: Text(l10n.typeGold)),
                DropdownMenuItem(value: AccountType.crypto, child: Text(l10n.typeCrypto)),
                DropdownMenuItem(value: AccountType.savings, child: Text(l10n.typeSavings)),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            const SizedBox(height: 14),
            // Initial Balance
            TextField(
              controller: _balanceController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.initialBalanceLabel,
                hintText: '۰',
                suffixText: currency,
                prefixIcon: const Icon(Icons.money_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: AppColors.coral,
              title: Text(
                provider.isPersian ? 'مانده منفی (بدهکاری اولیه حساب)' : 'Negative initial balance',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              value: _isNegativeBalance,
              onChanged: (v) => setState(() => _isNegativeBalance = v),
            ),
            if (_selectedType == AccountType.bankCard) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _cardNumberController,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                inputFormatters: const [IranianCardNumberFormatter()],
                onChanged: (_) => _syncDetectedBank(provider.isPersian),
                decoration: InputDecoration(
                  labelText: l10n.cardNumberOptional,
                  hintText: '6037 9974 1234 5678',
                  prefixIcon: const Icon(Icons.credit_card_rounded, size: 20),
                ),
              ),
              if (_detectedBank != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_detectedBank!.primaryColor, _detectedBank!.secondaryColor],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.isPersian
                              ? 'بانک شناسایی‌شده: ${_detectedBank!.nameFa}'
                              : 'Detected Bank: ${_detectedBank!.nameEn}',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.contactless_rounded, color: Colors.white70, size: 18),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _bankNameController,
                onChanged: (v) {
                  _bankNameManuallyEdited = v.trim().isNotEmpty;
                },
                decoration: InputDecoration(
                  labelText: l10n.bankNameOptional,
                  prefixIcon: const Icon(Icons.account_balance_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _accountNumberController,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: provider.isPersian ? 'شماره حساب (اختیاری)' : 'Account Number (optional)',
                  prefixIcon: const Icon(Icons.numbers_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _ibanController,
                textDirection: TextDirection.ltr,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: const [IranianIbanFormatter()],
                onChanged: (_) => _syncDetectedBank(provider.isPersian),
                decoration: InputDecoration(
                  labelText: provider.isPersian ? 'شماره شبا (اختیاری)' : 'IBAN / Sheba (optional)',
                  hintText: 'IR00 0000 0000 0000 0000 0000 00',
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Color Selector
            Text(
              l10n.accountColorLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppColors.entityColors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final color = AppColors.entityColors[idx];
                  final isSelected = color.value == _selectedColorValue;
                  return InkWell(
                    onTap: () => setState(() {
                      _selectedColorValue = color.value;
                      _colorManuallySelected = true;
                    }),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Include In Total Switch
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.includeInTotalBalance, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(
                l10n.includeInTotalDesc,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                ),
              ),
              value: _includeInTotal,
              activeColor: AppColors.emerald,
              onChanged: (val) => setState(() => _includeInTotal = val),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveAccount,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(l10n.saveAndCreateAccount, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
