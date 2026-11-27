import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/person_model.dart';
import '../../../providers/app_provider.dart';

class AddContactDebtSheet extends StatefulWidget {
  final PersonModel? existingPerson;

  const AddContactDebtSheet({
    super.key,
    this.existingPerson,
  });

  @override
  State<AddContactDebtSheet> createState() => _AddContactDebtSheetState();
}

class _AddContactDebtSheetState extends State<AddContactDebtSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _theyOweMe = true; // true: they owe me, false: I owe them
  final int _selectedColorValue = AppColors.violet.value;

  @override
  void initState() {
    super.initState();
    if (widget.existingPerson != null) {
      final p = widget.existingPerson!;
      _nameController.text = p.name;
      _phoneController.text = p.phoneNumber ?? '';
      _amountController.text = CurrencyFormatter.formatNumber(p.debtBalance.abs());
      _notesController.text = p.notes ?? '';
      _theyOweMe = p.debtBalance >= 0;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveContact() {
    final provider = context.read<AppProvider>();
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.contactNamePrompt)),
      );
      return;
    }

    final amount = CurrencyFormatter.parseAmount(_amountController.text);
    // Positive if they owe me, negative if I owe them
    final debtBalance = _theyOweMe ? amount : -amount;

    if (widget.existingPerson != null) {
      final updated = widget.existingPerson!.copyWith(
        name: name,
        phoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
        debtBalance: debtBalance,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      );
      provider.updatePerson(updated);
    } else {
      final newPerson = PersonModel(
        id: 'person_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        phoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
        debtBalance: debtBalance,
        avatarColorValue: _selectedColorValue,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
        bookId: provider.activeBookId,
      );
      provider.addPerson(newPerson);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                    color: AppColors.violet.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_add_rounded, color: AppColors.violet, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.existingPerson == null
                      ? l10n.addContactDebtSheetTitle
                      : l10n.editContactDebtSheetTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.contactFullNameLabel,
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.contactPhoneOptional,
                prefixIcon: const Icon(Icons.phone_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            // Debt Direction Selector
            Text(
              l10n.initialAccountStatus,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(l10n.theyOweMeRadio)),
                    selected: _theyOweMe,
                    selectedColor: AppColors.emerald.withOpacity(0.25),
                    backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                    side: BorderSide(
                      color: _theyOweMe ? AppColors.emerald : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    labelStyle: TextStyle(
                      color: _theyOweMe
                          ? AppColors.emerald
                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      fontWeight: _theyOweMe ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (val) => setState(() => _theyOweMe = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(l10n.iOweThemRadio)),
                    selected: !_theyOweMe,
                    selectedColor: AppColors.coral.withOpacity(0.25),
                    backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                    side: BorderSide(
                      color: !_theyOweMe ? AppColors.coral : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    labelStyle: TextStyle(
                      color: !_theyOweMe
                          ? AppColors.coral
                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      fontWeight: !_theyOweMe ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (val) => setState(() => _theyOweMe = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.initialDebtAmountLabel,
                hintText: '۰',
                suffixText: currency,
                prefixIcon: Icon(
                  _theyOweMe ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                  color: _theyOweMe ? AppColors.emerald : AppColors.coral,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: l10n.contactNoteOptional,
                prefixIcon: const Icon(Icons.note_alt_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveContact,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.violet,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(
                widget.existingPerson == null
                    ? l10n.saveContactAction
                    : l10n.editContactAction,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}