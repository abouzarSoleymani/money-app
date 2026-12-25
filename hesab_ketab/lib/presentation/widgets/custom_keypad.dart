import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/app_provider.dart';

class CustomKeypad extends StatelessWidget {
  final Function(String digit) onDigitPressed;
  final VoidCallback onDelete;
  final VoidCallback? onBiometric;
  final bool showBiometric;

  const CustomKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onDelete,
    this.onBiometric,
    this.showBiometric = false,
  });

  Widget _buildRow(BuildContext context, List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map((d) => _buildNumberButton(context, d)).toList(),
    );
  }

  Widget _buildNumberButton(BuildContext context, String digit) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPersian = context.watch<AppProvider?>()?.isPersian ?? true;

    return InkWell(
      onTap: () => onDigitPressed(digit),
      borderRadius: BorderRadius.circular(36),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkElevated : AppColors.lightSurface,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1.2,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Text(
          isPersian ? CurrencyFormatter.toPersianDigits(digit) : digit,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialButton(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(36),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkElevated.withOpacity(0.5)
              : AppColors.lightElevated.withOpacity(0.8),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(context, ['1', '2', '3']),
          const SizedBox(height: 16),
          _buildRow(context, ['4', '5', '6']),
          const SizedBox(height: 16),
          _buildRow(context, ['7', '8', '9']),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (showBiometric && onBiometric != null)
                _buildSpecialButton(
                  context,
                  icon: Icons.fingerprint_rounded,
                  color: AppColors.emerald,
                  onTap: onBiometric!,
                )
              else
                const SizedBox(width: 72, height: 72),
              _buildNumberButton(context, '0'),
              _buildSpecialButton(
                context,
                icon: Icons.backspace_outlined,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
