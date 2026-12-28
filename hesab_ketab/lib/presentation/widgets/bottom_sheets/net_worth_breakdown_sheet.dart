import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/app_provider.dart';

class NetWorthBreakdownSheet extends StatelessWidget {
  const NetWorthBreakdownSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    final liquid = provider.totalLiquidBalance;
    final assetsVal = provider.totalAssetsValue;
    final receivable = provider.totalDebtsReceivable;
    final payable = provider.totalDebtsPayable;
    final loansDebt = provider.loans.fold<double>(0.0, (acc, l) => acc + l.remainingDebt);
    final creditDebt = provider.totalCreditUsed;
    final commitAsset = provider.totalCommitmentsAsset;
    final commitDebt = provider.totalCommitmentsDebt;
    final netWorth = provider.netWorth;

    String fmt(double amount) => CurrencyFormatter.formatAmount(
          amount,
          currency: currency,
          usePersianDigits: isPersian,
        );

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (ctx, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 12),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.account_balance_rounded, color: AppColors.gold, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isPersian ? 'جزئیات خالص دارایی کل' : 'Net Worth Breakdown',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      fmt(netWorth),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: netWorth >= 0 ? AppColors.gold : AppColors.coral,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildSummaryBanner(
                      isDark: isDark,
                      isPersian: isPersian,
                      positiveTotal: liquid + assetsVal + receivable + commitAsset,
                      negativeTotal: payable + loansDebt + creditDebt + commitDebt,
                      fmt: fmt,
                    ),
                    const SizedBox(height: 18),
                    _buildSection(
                      isDark: isDark,
                      title: isPersian ? '۱. موجودی نقد و حساب‌ها (+)' : '1. Liquid Cash & Accounts (+)',
                      total: fmt(liquid),
                      accentColor: AppColors.emerald,
                      emptyText: isPersian ? 'حسابی ثبت نشده است' : 'No accounts',
                      items: provider.accounts.map((a) {
                        final baseVal = provider.convertToBaseCurrency(a.balance, a.currency);
                        final subtitle = a.bankName?.isNotEmpty == true
                            ? a.bankName!
                            : a.currency;
                        return _DetailRowData(
                          title: a.name,
                          subtitle: a.includeInTotal
                              ? subtitle
                              : '$subtitle • ${isPersian ? 'خارج از جمع کل' : 'Excluded'}',
                          value: fmt(baseVal),
                          muted: !a.includeInTotal,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _buildSection(
                      isDark: isDark,
                      title: isPersian ? '۲. سبد دارایی‌ها و سرمایه (+)' : '2. Assets Portfolio (+)',
                      total: fmt(assetsVal),
                      accentColor: AppColors.gold,
                      emptyText: isPersian ? 'دارایی ثبت نشده است' : 'No assets',
                      items: provider.assets.map((a) {
                        final pct = a.profitLossPercent;
                        final pctStr = CurrencyFormatter.formatNumber(pct, usePersianDigits: isPersian, decimalDigits: 1);
                        return _DetailRowData(
                          title: a.title,
                          subtitle: '${a.getTypeName(provider.appLanguage)} • ${pct >= 0 ? '+' : ''}$pctStr%',
                          value: fmt(a.totalCurrentValue),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _buildSection(
                      isDark: isDark,
                      title: isPersian ? '۳. طلب از اشخاص (+)' : '3. Receivables (+)',
                      total: fmt(receivable),
                      accentColor: AppColors.emerald,
                      emptyText: isPersian ? 'طلبی ثبت نشده است' : 'No receivables',
                      items: provider.people.where((p) => p.owesMe).map((p) {
                        return _DetailRowData(
                          title: p.name,
                          subtitle: isPersian ? 'طلبکار هستید' : 'Owes you',
                          value: fmt(p.debtBalance),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _buildSection(
                      isDark: isDark,
                      title: isPersian ? '۴. بدهی به اشخاص (-)' : '4. Payables (-)',
                      total: '- ${fmt(payable)}',
                      accentColor: AppColors.coral,
                      emptyText: isPersian ? 'بدهی شخصی وجود ندارد' : 'No payables',
                      items: provider.people.where((p) => p.iOweThem).map((p) {
                        return _DetailRowData(
                          title: p.name,
                          subtitle: isPersian ? 'بدهکار هستید' : 'You owe',
                          value: '- ${fmt(p.debtBalance.abs())}',
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _buildSection(
                      isDark: isDark,
                      title: isPersian ? '۵. مانده اقساط وام‌ها (-)' : '5. Remaining Loans (-)',
                      total: '- ${fmt(loansDebt)}',
                      accentColor: AppColors.coral,
                      emptyText: isPersian ? 'وام فعالی وجود ندارد' : 'No active loans',
                      items: provider.loans.where((l) => l.remainingDebt > 0).map((l) {
                        return _DetailRowData(
                          title: l.name,
                          subtitle: isPersian
                              ? '${CurrencyFormatter.formatDigits(l.remainingInstallments, usePersianDigits: true)} قسط باقی‌مانده'
                              : '${l.remainingInstallments} installments left',
                          value: '- ${fmt(l.remainingDebt)}',
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _buildSection(
                      isDark: isDark,
                      title: isPersian ? '۶. بدهی کیف پول‌های اعتباری (-)' : '6. Credit Wallets Debt (-)',
                      total: '- ${fmt(creditDebt)}',
                      accentColor: AppColors.coral,
                      emptyText: isPersian ? 'بدهی اعتباری وجود ندارد' : 'No credit wallet debt',
                      items: provider.creditWallets.where((w) => w.usedCredit > 0).map((w) {
                        return _DetailRowData(
                          title: w.name,
                          subtitle: isPersian
                              ? 'سقف: ${fmt(w.creditLimit)} • آزاد: ${fmt(w.availableCredit)}'
                              : 'Limit: ${fmt(w.creditLimit)}',
                          value: '- ${fmt(w.usedCredit)}',
                        );
                      }).toList(),
                    ),
                    if (commitAsset > 0) ...[
                      const SizedBox(height: 14),
                      _buildSection(
                        isDark: isDark,
                        title: isPersian ? '۷. پس‌انداز صندوق‌های خانگی (+)' : '7. Family Fund Savings (+)',
                        total: fmt(commitAsset),
                        accentColor: AppColors.emerald,
                        emptyText: '',
                        items: provider.commitments.where((c) => c.netWorthAssetContribution > 0).map((c) {
                          return _DetailRowData(
                            title: c.title,
                            subtitle: isPersian ? 'در انتظار قرعه‌کشی' : 'Pending payout',
                            value: fmt(c.netWorthAssetContribution),
                          );
                        }).toList(),
                      ),
                    ],
                    if (commitDebt > 0) ...[
                      const SizedBox(height: 14),
                      _buildSection(
                        isDark: isDark,
                        title: isPersian ? 'مانده اقساط و تعهدات (-)' : 'Commitments & Installments (-)',
                        total: '- ${fmt(commitDebt)}',
                        accentColor: AppColors.coral,
                        emptyText: '',
                        items: provider.commitments.where((c) => c.netWorthDebtContribution > 0).map((c) {
                          return _DetailRowData(
                            title: c.title,
                            subtitle: isPersian
                                ? '${CurrencyFormatter.formatDigits(c.remainingInstallmentsCount, usePersianDigits: true)} قسط باقی‌مانده'
                                : '${c.remainingInstallmentsCount} left',
                            value: '- ${fmt(c.netWorthDebtContribution)}',
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryBanner({
    required bool isDark,
    required bool isPersian,
    required double positiveTotal,
    required double negativeTotal,
    required String Function(double) fmt,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPersian ? 'جمع کل دارایی‌ها و طلب‌ها' : 'Total Assets & Cash',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fmt(positiveTotal),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.emerald),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPersian ? 'جمع کل بدهی‌ها و وام‌ها' : 'Total Debts & Loans',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fmt(negativeTotal),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.coral),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required bool isDark,
    required String title,
    required String total,
    required Color accentColor,
    required String emptyText,
    required List<_DetailRowData> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              Text(
                total,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Text(
              emptyText,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
              ),
            )
          else
            ...items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: item.muted
                                  ? (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight)
                                  : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                            ),
                          ),
                          Text(
                            item.subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: item.muted
                            ? (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight)
                            : accentColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DetailRowData {
  final String title;
  final String subtitle;
  final String value;
  final bool muted;

  const _DetailRowData({
    required this.title,
    required this.subtitle,
    required this.value,
    this.muted = false,
  });
}
