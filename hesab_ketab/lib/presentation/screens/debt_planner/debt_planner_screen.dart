import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/financial_math.dart';
import '../../../providers/app_provider.dart';

class DebtPlannerScreen extends StatefulWidget {
  const DebtPlannerScreen({super.key});

  @override
  State<DebtPlannerScreen> createState() => _DebtPlannerScreenState();
}

class _DebtPlannerScreenState extends State<DebtPlannerScreen> {
  DebtStrategy _strategy = DebtStrategy.snowball;
  double _extraMonthlyBudget = 2000000.0; // 2 Million Toman extra default

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;
    final l10n = context.l10n;

    // Build unified debts list from loans and personal payables
    List<DebtItem> debts = [];

    for (var loan in provider.loans.where((l) => !l.isFullyPaid)) {
      debts.add(DebtItem(
        id: loan.id,
        name: loan.name,
        balance: loan.remainingDebt,
        minPayment: loan.installmentAmount,
        apr: loan.calculatedImpliedApr > 0 ? loan.calculatedImpliedApr : 18.0,
      ));
    }

    for (var p in provider.people.where((p) => p.iOweThem)) {
      debts.add(DebtItem(
        id: p.id,
        name: '${l10n.debtToPersonPrefix} ${p.name}',
        balance: p.debtBalance.abs(),
        minPayment: p.debtBalance.abs() / 10, // Default 10-month payoff target
        apr: 0.0, // Personal debt usually 0% APR
      ));
    }

    // Run simulations for both strategies to compare
    final snowballResult = FinancialMath.simulateDebtPayoff(
      debts: debts,
      extraMonthlyBudget: _extraMonthlyBudget,
      strategy: DebtStrategy.snowball,
    );

    final avalancheResult = FinancialMath.simulateDebtPayoff(
      debts: debts,
      extraMonthlyBudget: _extraMonthlyBudget,
      strategy: DebtStrategy.avalanche,
    );

    final activeResult = _strategy == DebtStrategy.snowball ? snowballResult : avalancheResult;
    final interestDiff = (snowballResult.totalInterestPaid - avalancheResult.totalInterestPaid).abs();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(l10n.debtPlannerTitle),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Strategy Toggle Header
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  _buildStrategyTab(
                    label: l10n.debtSnowballMethod,
                    subtitle: l10n.smallestBalanceFirst,
                    strategy: DebtStrategy.snowball,
                    color: AppColors.cyan,
                    isDark: isDark,
                  ),
                  _buildStrategyTab(
                    label: l10n.debtAvalancheMethod,
                    subtitle: l10n.highestAprFirst,
                    strategy: DebtStrategy.avalanche,
                    color: AppColors.coral,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Extra Monthly Budget Slider Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 14, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.extraMonthlyPaymentLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatAmount(_extraMonthlyBudget, currency: currency, usePersianDigits: isPersian),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.emerald),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.emerald,
                      thumbColor: AppColors.emerald,
                      overlayColor: AppColors.emerald.withOpacity(0.2),
                    ),
                    child: Slider(
                      value: _extraMonthlyBudget,
                      min: 0,
                      max: 20000000, // Up to 20M Toman
                      divisions: 40,
                      onChanged: (val) => setState(() => _extraMonthlyBudget = val),
                    ),
                  ),
                  Text(
                    l10n.acceleratedTimelineDesc,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Simulation KPI Result Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? (_strategy == DebtStrategy.snowball
                          ? [const Color(0xFF132E3A), const Color(0xFF0F1E26)]
                          : [const Color(0xFF381F25), const Color(0xFF221317)])
                      : (_strategy == DebtStrategy.snowball
                          ? [const Color(0xFFE0F7FA), const Color(0xFFFFFFFF)]
                          : [const Color(0xFFFFEBEE), const Color(0xFFFFFFFF)]),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: (_strategy == DebtStrategy.snowball ? AppColors.cyan : AppColors.coral)
                      .withOpacity(0.4),
                  width: 1.5,
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: (_strategy == DebtStrategy.snowball ? AppColors.cyan : AppColors.coral)
                              .withOpacity(0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.monthsToDebtFree,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${CurrencyFormatter.formatDigits(activeResult.totalMonths, usePersianDigits: isPersian)} ${l10n.monthSuffix}',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_strategy == DebtStrategy.snowball ? AppColors.cyan : AppColors.coral)
                              .withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _strategy == DebtStrategy.snowball ? Icons.ac_unit_rounded : Icons.landscape_rounded,
                          color: _strategy == DebtStrategy.snowball ? AppColors.cyan : AppColors.coral,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.totalInterestCostTitle,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatAmount(activeResult.totalInterestPaid, currency: currency, usePersianDigits: isPersian),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l10n.totalSurplusCostLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatAmount(interestDiff, currency: currency, usePersianDigits: isPersian),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.gold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Included Debts List
            Text(
              l10n.acceleratedTimeline,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 12),
            if (debts.isEmpty)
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
                    const Icon(Icons.check_circle_outline_rounded, size: 36, color: AppColors.emerald),
                    const SizedBox(height: 8),
                    Text(
                      l10n.noLoansInBook,
                      style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              )
            else
              ...debts.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.minPaymentPrefix} ${CurrencyFormatter.formatAmount(d.minPayment, currency: currency, usePersianDigits: isPersian)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.formatAmount(d.balance, currency: currency, usePersianDigits: isPersian),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.coral),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'APR: ${CurrencyFormatter.formatNumber(d.apr, usePersianDigits: isPersian, decimalDigits: 1)}%',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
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

  Widget _buildStrategyTab({
    required String label,
    required String subtitle,
    required DebtStrategy strategy,
    required Color color,
    required bool isDark,
  }) {
    final isSelected = _strategy == strategy;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _strategy = strategy),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? Border.all(color: color, width: 1.5) : null,
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? color
                      : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected
                      ? color
                      : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}