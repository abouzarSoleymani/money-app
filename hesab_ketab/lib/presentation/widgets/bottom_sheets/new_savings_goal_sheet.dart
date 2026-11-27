import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/goal_model.dart';
import '../../../providers/app_provider.dart';

class NewSavingsGoalSheet extends StatefulWidget {
  final GoalModel? existingGoal;

  const NewSavingsGoalSheet({
    super.key,
    this.existingGoal,
  });

  @override
  State<NewSavingsGoalSheet> createState() => _NewSavingsGoalSheetState();
}

class _NewSavingsGoalSheetState extends State<NewSavingsGoalSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _currentController = TextEditingController();

  int _selectedColorValue = AppColors.gold.value;
  int _selectedIconCodePoint = Icons.savings_rounded.codePoint;

  static const List<IconData> _goalIcons = [
    Icons.savings_rounded,
    Icons.directions_car_rounded,
    Icons.home_rounded,
    Icons.flight_takeoff_rounded,
    Icons.laptop_mac_rounded,
    Icons.phone_iphone_rounded,
    Icons.school_rounded,
    Icons.fitness_center_rounded,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingGoal != null) {
      final g = widget.existingGoal!;
      _titleController.text = g.title;
      _targetController.text = CurrencyFormatter.formatNumber(g.targetAmount);
      _currentController.text = CurrencyFormatter.formatNumber(g.currentAmount);
      _selectedColorValue = g.colorValue;
      _selectedIconCodePoint = g.iconCodePoint;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _currentController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    final provider = context.read<AppProvider>();
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.goalTitlePrompt)),
      );
      return;
    }

    final target = CurrencyFormatter.parseAmount(_targetController.text);
    if (target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.goalAmountPrompt)),
      );
      return;
    }

    final current = CurrencyFormatter.parseAmount(_currentController.text);

    if (widget.existingGoal != null) {
      final updated = widget.existingGoal!.copyWith(
        title: title,
        targetAmount: target,
        currentAmount: current,
        colorValue: _selectedColorValue,
        iconCodePoint: _selectedIconCodePoint,
      );
      provider.updateGoal(updated);
    } else {
      final newGoal = GoalModel(
        id: 'goal_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        targetAmount: target,
        currentAmount: current,
        deadlineDate: DateTime.now().add(const Duration(days: 180)),
        colorValue: _selectedColorValue,
        iconCodePoint: _selectedIconCodePoint,
        bookId: provider.activeBookId,
      );
      provider.addGoal(newGoal);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currency == 'IRT' ? (isPersian ? 'تومان' : 'Toman') : provider.currency;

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
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.stars_rounded, color: AppColors.gold, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.existingGoal == null
                      ? l10n.newGoalSheetTitle
                      : l10n.editGoalSheetTitle,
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
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.goalTitleLabel,
                prefixIcon: const Icon(Icons.flag_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.finalTargetAmountLabel,
                suffixText: currency,
                prefixIcon: const Icon(Icons.monetization_on_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _currentController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.collectedAmountSoFar,
                hintText: '۰',
                suffixText: currency,
                prefixIcon: const Icon(Icons.account_balance_wallet_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.chooseGoalIcon,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _goalIcons.map((ic) {
                final isSel = ic.codePoint == _selectedIconCodePoint;
                return InkWell(
                  onTap: () => setState(() => _selectedIconCodePoint = ic.codePoint),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.gold.withOpacity(0.2)
                          : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                      borderRadius: BorderRadius.circular(12),
                      border: isSel
                          ? Border.all(color: AppColors.gold, width: 2)
                          : Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Icon(
                      ic,
                      color: isSel
                          ? AppColors.gold
                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      size: 22,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(
                widget.existingGoal == null
                    ? l10n.createSavingsGoalAction
                    : l10n.editGoalAction,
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