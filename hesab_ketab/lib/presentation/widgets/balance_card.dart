import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/app_provider.dart';
import 'bottom_sheets/net_worth_breakdown_sheet.dart';

class BalanceCard extends StatelessWidget {
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;
  final VoidCallback onTransfer;
  final VoidCallback onAnalytics;

  const BalanceCard({
    super.key,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onTransfer,
    required this.onAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isHidden = provider.isBalanceHidden;
    final totalBalance = provider.totalLiquidBalance;
    final netWorth = provider.netWorth;
    final currency = provider.currencyName;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [
                  Color(0xFF1E2D3D),
                  Color(0xFF131D28),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFF0FDF4),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.emerald.withOpacity(0.25)
              : AppColors.emerald.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? AppColors.emerald.withOpacity(0.08)
                : AppColors.emerald.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.emerald,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.liquidAndCards,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => provider.toggleBalanceVisibility(),
                icon: Icon(
                  isHidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  size: 20,
                ),
                tooltip: isHidden ? l10n.showBalance : l10n.hideBalance,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isHidden
                ? '••••••••••'
                : CurrencyFormatter.formatAmount(
                    totalBalance,
                    currency: currency,
                    usePersianDigits: isPersian,
                  ),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                builder: (_) => const NetWorthBreakdownSheet(),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${l10n.netWorth}: ',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    isHidden
                        ? '••••'
                        : CurrencyFormatter.formatAmount(
                            netWorth,
                            currency: currency,
                            usePersianDigits: isPersian,
                          ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 13,
                    color: AppColors.gold.withOpacity(0.85),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Divider(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton(
                label: l10n.deposit,
                icon: Icons.arrow_downward_rounded,
                color: AppColors.emerald,
                onTap: onDeposit,
                isDark: isDark,
              ),
              _buildActionButton(
                label: l10n.withdraw,
                icon: Icons.arrow_upward_rounded,
                color: AppColors.coral,
                onTap: onWithdraw,
                isDark: isDark,
              ),
              _buildActionButton(
                label: l10n.transfer,
                icon: Icons.swap_horiz_rounded,
                color: AppColors.cyan,
                onTap: onTransfer,
                isDark: isDark,
              ),
              _buildActionButton(
                label: l10n.analytics,
                icon: Icons.analytics_outlined,
                color: AppColors.blue,
                onTap: onAnalytics,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.16),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.3), width: 1),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
