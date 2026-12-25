import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_keypad.dart';
import '../main/main_navigation_screen.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 12.0)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.isBiometricEnabled) {
        _onBiometric();
      }
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigit(String d) {
    final auth = context.read<AuthProvider>();
    if (auth.enteredPin.length < 4) {
      auth.appendPinDigit(d);
      if (auth.enteredPin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onDelete() {
    final auth = context.read<AuthProvider>();
    auth.deletePinDigit();
  }

  void _verifyPin() {
    final l10n = context.l10n;
    final auth = context.read<AuthProvider>();
    final success = auth.verifyAndUnlock();
    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else {
      setState(() => _hasError = true);
      _shakeController.forward(from: 0.0).then((_) {
        setState(() => _hasError = false);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pinIncorrect),
          backgroundColor: AppColors.coral,
        ),
      );
    }
  }

  Future<void> _onBiometric({bool isManual = false}) async {
    final l10n = context.l10n;
    final auth = context.read<AuthProvider>();
    final success = await auth.authenticateWithBiometrics();
    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else if (isManual && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.biometricAuthFailed),
          backgroundColor: AppColors.coral,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPersian = context.watch<AppProvider>().isPersian;
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pinLength = auth.enteredPin.length;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Title & Shield
              Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emerald.withOpacity(0.12)
                          : AppColors.emerald.withOpacity(0.08),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.emerald.withOpacity(isDark ? 0.3 : 0.2),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: AppColors.emerald,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.emerald),
                        const SizedBox(width: 6),
                        Text(
                          l10n.securityShield,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.pinLock,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.enterSecurityPin,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              // 4-Dot Indicator with Shake Animation and Status Chip
              Column(
                children: [
                  AnimatedBuilder(
                    animation: _shakeAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_hasError ? _shakeAnimation.value : 0, 0),
                        child: child,
                      );
                    },
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          final isFilled = index < pinLength;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: isFilled
                                  ? (_hasError ? AppColors.coral : AppColors.emerald)
                                  : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isFilled
                                    ? (_hasError ? AppColors.coral : AppColors.emerald)
                                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                width: 1.8,
                              ),
                              boxShadow: isFilled
                                  ? [
                                      BoxShadow(
                                        color: (_hasError ? AppColors.coral : AppColors.emerald)
                                            .withOpacity(0.35),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                    ]
                                  : null,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      pinLength == 0
                          ? l10n.enter4Digits
                          : l10n.digitsRemaining(CurrencyFormatter.formatDigits(4 - pinLength, usePersianDigits: isPersian)),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                ],
              ),
              // Custom Numeric Keypad
              CustomKeypad(
                onDigitPressed: _onDigit,
                onDelete: _onDelete,
                onBiometric: () => _onBiometric(isManual: true),
                showBiometric: auth.isBiometricEnabled,
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}
