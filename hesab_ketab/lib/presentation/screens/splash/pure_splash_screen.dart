import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/auth_provider.dart';
import '../onboarding/onboarding_screen.dart';
import '../lock/pin_lock_screen.dart';
import '../main/main_navigation_screen.dart';

/// Luxury Fintech Splash Screen aligned with the Stitch design & AppColors palette.
class PureSplashScreen extends StatefulWidget {
  const PureSplashScreen({super.key});

  @override
  State<PureSplashScreen> createState() => _PureSplashScreenState();
}

class _PureSplashScreenState extends State<PureSplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _motionController;

  @override
  void initState() {
    super.initState();
    _motionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _navigateAfterDelay();
  }

  void _navigateAfterDelay() {
    Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final app = context.read<AppProvider>();

      final Widget nextScreen;
      if (!app.hasCompletedOnboarding) {
        nextScreen = const OnboardingScreen();
      } else if (auth.isLocked) {
        nextScreen = const PinLockScreen();
      } else {
        nextScreen = const MainNavigationScreen();
      }

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => nextScreen,
          transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    });
  }

  @override
  void dispose() {
    _motionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final titleColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Dual Radial Ambient Glow (Emerald + Soft Violet)
            Positioned.fill(
              child: Center(
                child: AnimatedBuilder(
                  animation: _motionController,
                  builder: (context, _) {
                    final pulse = math.sin(_motionController.value * 2 * math.pi);
                    return Container(
                      width: 340 + (pulse * 18),
                      height: 340 + (pulse * 18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.emerald.withOpacity(isDark ? 0.16 : 0.12),
                            AppColors.violet.withOpacity(isDark ? 0.10 : 0.06),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.48, 1.0],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Centerpiece Emblem, Title & Bottom Shimmer Bar
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),

                  // Sleek Squircle Emblem with 1px Gradient Border
                  AnimatedBuilder(
                    animation: _motionController,
                    builder: (context, child) {
                      final scale = 1.0 + (math.sin(_motionController.value * 2 * math.pi) * 0.025);
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      width: 112,
                      height: 112,
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.emerald, AppColors.cyan],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.emerald.withOpacity(isDark ? 0.28 : 0.2),
                            blurRadius: 32,
                            spreadRadius: -4,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26.5),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: AppColors.emerald,
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // App Title
                  Text(
                    l10n.appTitle,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // App Subtitle
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      l10n.appSlogan,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: subtitleColor,
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Subtle Offline Security Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface.withOpacity(0.85) : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.emerald,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.appOfflineBadge,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Minimal Emerald Shimmer Loading Bar
                  SizedBox(
                    width: 120,
                    height: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: AnimatedBuilder(
                        animation: _motionController,
                        builder: (context, _) {
                          return LinearProgressIndicator(
                            value: null,
                            backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            valueColor: const AlwaysStoppedAnimation(AppColors.emerald),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
