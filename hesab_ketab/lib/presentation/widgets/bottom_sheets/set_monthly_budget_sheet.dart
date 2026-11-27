import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/app_provider.dart';

class SetMonthlyBudgetSheet extends StatefulWidget {
  const SetMonthlyBudgetSheet({super.key});

  @override
  State<SetMonthlyBudgetSheet> createState() => _SetMonthlyBudgetSheetState();
}

class _SetMonthlyBudgetSheetState extends State<SetMonthlyBudgetSheet> {
  late final TextEditingController _amountController;
  late bool _rollover;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    _amountController = TextEditingController(
      text: provider.monthlyBudget > 0 ? CurrencyFormatter.formatNumber(provider.monthlyBudget) : '',
    );
    _rollover = provider.budgetRollover;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _applyPreset(double amount) {
    setState(() {
      _amountController.text = CurrencyFormatter.formatNumber(amount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.speed_rounded, color: AppColors.gold, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.setMonthlyBudget,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.setBudgetCardDesc,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),

              // Amount Input
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: const [ThousandsSeparatorInputFormatter()],
                autofocus: true,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  labelText: l10n.budgetLimit,
                  hintText: '۰ $currency',
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                ),
              ),
              const SizedBox(height: 12),

              // Presets
              Wrap(
                spacing: 8,
                children: [
                  5000000.0,
                  10000000.0,
                  20000000.0,
                  30000000.0,
                  50000000.0,
                ].map((val) {
                  return ActionChip(
                    label: Text(
                      '${CurrencyFormatter.formatNumber(val / 1000000, usePersianDigits: isPersian)} ${l10n.millionSuffix} $currency',
                      style: const TextStyle(fontSize: 11),
                    ),
                    onPressed: () => _applyPreset(val),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Rollover Switch
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: SwitchListTile(
                  secondary: const Icon(Icons.history_toggle_off_rounded, color: AppColors.emerald),
                  title: Text(
                    l10n.budgetRollover,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    l10n.budgetRolloverDesc,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  value: _rollover,
                  activeColor: AppColors.emerald,
                  onChanged: (val) => setState(() => _rollover = val),
                ),
              ),
              const SizedBox(height: 20),

              // Save & Clear Action Buttons
              Row(
                children: [
                  if (provider.monthlyBudget > 0) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.coral),
                      onPressed: () {
                        provider.setMonthlyBudget(0.0);
                        Navigator.pop(context);
                      },
                      child: Text(l10n.deleteBudgetAction),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        final parsed = CurrencyFormatter.parseAmount(_amountController.text);
                        provider.setMonthlyBudget(parsed);
                        provider.setBudgetRollover(_rollover);
                        Navigator.pop(context);
                      },
                      child: Text(
                        l10n.save,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

