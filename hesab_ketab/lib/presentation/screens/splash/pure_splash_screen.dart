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

/// Luxury Splash Screen with fluid physics and bilingual support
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
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _navigateAfterDelay();
  }

  void _navigateAfterDelay() {
    Timer(const Duration(milliseconds: 2700), () {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final app = context.read<AppProvider>();

      if (!app.hasCompletedOnboarding) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const OnboardingScreen(),
            transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      } else if (auth.isLocked) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const PinLockScreen(),
            transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MainNavigationScreen(),
            transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _motionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final lang = app.appLanguage;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF070B12), Color(0xFF0F1725), Color(0xFF090E18)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFAFBFD), Color(0xFFF1F5F9), Color(0xFFE8EEF5)],
          );

    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: SafeArea(
          child: Stack(
            children: [
              // Ambient Floating Light Motes
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _motionController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _AmbientParticlesPainter(
                        progress: _motionController.value,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              ),

              // Radial Aura
              Positioned.fill(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _motionController,
                    builder: (context, _) {
                      final pulse = math.sin(_motionController.value * 2 * math.pi) * 0.15;
                      return Container(
                        width: 320 + (pulse * 30),
                        height: 320 + (pulse * 30),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (isDark ? const Color(0xFFE0B94A) : const Color(0xFFF59E0B))
                                  .withOpacity(isDark ? 0.12 : 0.14),
                              (isDark ? const Color(0xFF3FBC99) : const Color(0xFF0D9488))
                                  .withOpacity(isDark ? 0.08 : 0.07),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Central Content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),

                    // Luxury Bubble Coin Hero
                    AnimatedBuilder(
                      animation: _motionController,
                      builder: (context, _) {
                        return _LuxuryBubbleCoinHero(
                          progress: _motionController.value,
                          isDark: isDark,
                          lang: lang,
                        );
                      },
                    ),

                    const SizedBox(height: 38),

                    // App Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: titleColor,
                            shadows: [
                              Shadow(
                                color: (isDark ? Colors.black : const Color(0xFF0F172A))
                                    .withOpacity(isDark ? 0.6 : 0.1),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // App Slogan
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l10n.appSlogan,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: subtitleColor,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Offline Security Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.06)
                            : Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.12)
                              : const Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.25 : 0.04),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.emerald,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.emerald,
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            l10n.appOfflineBadge,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: subtitleColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Loading indicator
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation(
                          isDark ? const Color(0xFF3FBC99) : const Color(0xFF0D9488),
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hero Widget with physics and 3D coin
class _LuxuryBubbleCoinHero extends StatelessWidget {
  final double progress;
  final bool isDark;
  final String lang;

  const _LuxuryBubbleCoinHero({
    required this.progress,
    required this.isDark,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final bubbleAngle = math.sin(progress * 2 * math.pi);
    final bubbleSwayX = bubbleAngle * 22.0;
    final bubbleBobY = -math.cos(progress * 4 * math.pi).abs() * 6.0;
    final bubbleTilt = bubbleAngle * 0.08;

    final coinAngle = math.sin((progress * 2 * math.pi) - 0.28);
    final coinSwayX = coinAngle * 17.0;
    final coinBobY = -math.cos((progress * 4 * math.pi) - 0.28).abs() * 5.0;
    final coinTilt = coinAngle * 0.12;

    return SizedBox(
      width: 170,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(bubbleSwayX * 0.4, 68),
            child: Container(
              width: 110,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : const Color(0xFF334155))
                        .withOpacity(isDark ? 0.4 : 0.15),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(bubbleSwayX, bubbleBobY),
            child: Transform.rotate(
              angle: bubbleTilt,
              child: _CrystalGlassOrb(isDark: isDark),
            ),
          ),
          Transform.translate(
            offset: Offset(coinSwayX, coinBobY),
            child: Transform.rotate(
              angle: coinTilt,
              child: _BullionGoldCoin(tiltFactor: coinAngle, lang: lang),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrystalGlassOrb extends StatelessWidget {
  final bool isDark;

  const _CrystalGlassOrb({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 144,
      height: 144,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.45),
          radius: 0.95,
          colors: [
            Colors.white.withOpacity(isDark ? 0.32 : 0.65),
            Colors.white.withOpacity(isDark ? 0.08 : 0.20),
            (isDark ? const Color(0xFF00CEC9) : const Color(0xFF38BDF8)).withOpacity(0.06),
            (isDark ? const Color(0xFFE0B94A) : const Color(0xFFF59E0B)).withOpacity(0.08),
            Colors.white.withOpacity(isDark ? 0.22 : 0.45),
          ],
          stops: const [0.0, 0.4, 0.7, 0.9, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(isDark ? 0.45 : 0.8),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? const Color(0xFF3FBC99) : const Color(0xFF0D9488))
                .withOpacity(isDark ? 0.16 : 0.12),
            blurRadius: 26,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 14,
            left: 20,
            child: Transform.rotate(
              angle: -0.65,
              child: Container(
                width: 44,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.95),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 14,
            right: 22,
            child: Transform.rotate(
              angle: -0.65,
              child: Container(
                width: 30,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.white.withOpacity(0.65),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BullionGoldCoin extends StatelessWidget {
  final double tiltFactor;
  final String lang;

  const _BullionGoldCoin({required this.tiltFactor, required this.lang});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shineOffset = tiltFactor * 0.4;

    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment(-0.8 + shineOffset, -0.8),
          end: Alignment(0.8 + shineOffset, 0.8),
          colors: const [
            Color(0xFFFFF7D6),
            Color(0xFFFFD54F),
            Color(0xFFFFB300),
            Color(0xFFC67C00),
            Color(0xFF8F5300),
          ],
          stops: const [0.0, 0.25, 0.55, 0.85, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5A3200).withOpacity(0.55),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFFFFC107).withOpacity(0.4),
            blurRadius: 18,
            spreadRadius: -2,
          ),
        ],
        border: Border.all(
          color: const Color(0xFFFFF9C4),
          width: 2.2,
        ),
      ),
      child: Center(
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFB300),
                Color(0xFFFFD54F),
                Color(0xFFFFA000),
              ],
            ),
            border: Border.all(
              color: const Color(0xFFA06000).withOpacity(0.7),
              width: 1.6,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(54, 54),
                painter: _CoinMilledEdgePainter(),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    l10n.appMonogram,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF6B3A00),
                      letterSpacing: -1.0,
                    ),
                  ),
                  Text(
                    l10n.appMonogram,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFFFDF0),
                      letterSpacing: -1.0,
                      shadows: [
                        Shadow(
                          color: Color(0xFF542E00),
                          offset: Offset(0, 1.8),
                          blurRadius: 1.5,
                        ),
                      ],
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

class _CoinMilledEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1.5;
    final paint = Paint()
      ..color = const Color(0xFF9E6000).withOpacity(0.4)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const count = 36;
    for (int i = 0; i < count; i++) {
      final angle = (i * 2 * math.pi) / count;
      final x1 = center.dx + (radius - 2.5) * math.cos(angle);
      final y1 = center.dy + (radius - 2.5) * math.sin(angle);
      final x2 = center.dx + radius * math.cos(angle);
      final y2 = center.dy + radius * math.sin(angle);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AmbientParticlesPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _AmbientParticlesPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final baseColor = isDark ? const Color(0xFFE0B94A) : const Color(0xFF0D9488);

    final particles = [
      Offset(size.width * 0.22, size.height * 0.35),
      Offset(size.width * 0.78, size.height * 0.28),
      Offset(size.width * 0.15, size.height * 0.62),
      Offset(size.width * 0.85, size.height * 0.58),
      Offset(size.width * 0.32, size.height * 0.75),
    ];

    for (int i = 0; i < particles.length; i++) {
      final p = particles[i];
      final offsetPhase = (progress + (i * 0.2)) % 1.0;
      final yFloat = math.sin(offsetPhase * 2 * math.pi) * 8.0;
      final xFloat = math.cos(offsetPhase * 2 * math.pi) * 5.0;
      final alpha = (math.sin(offsetPhase * math.pi) * 0.25).clamp(0.04, 0.35);

      paint.color = baseColor.withOpacity(alpha);
      canvas.drawCircle(Offset(p.dx + xFloat, p.dy + yFloat), 2.5 + (i % 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
