import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/app_provider.dart';
import '../main/main_navigation_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedCurrency = 'IRT';
  String _selectedLanguage = 'fa';
  String _selectedCalendar = 'jalali';

  void _finishOnboarding() {
    final provider = context.read<AppProvider>();
    provider.setLanguage(_selectedLanguage);
    provider.setCalendarType(_selectedCalendar);
    provider.setCurrency(_selectedCurrency);
    provider.completeOnboarding();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen(startTour: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> slides = [
      {
        'title': l10n.onboardingTitle1,
        'desc': l10n.onboardingDesc1,
        'icon': Icons.shield_rounded,
        'color': AppColors.emerald,
      },
      {
        'title': l10n.onboardingTitle2,
        'desc': l10n.onboardingDesc2,
        'icon': Icons.calendar_month_rounded,
        'color': AppColors.gold,
      },
      {
        'title': l10n.onboardingTitle3,
        'desc': l10n.onboardingDesc3,
        'icon': Icons.auto_graph_rounded,
        'color': AppColors.violet,
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Top Skip button
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _finishOnboarding,
                  child: Text(
                    l10n.skip,
                    style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemBuilder: (context, idx) {
                    final slide = slides[idx];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: (slide['color'] as Color).withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: (slide['color'] as Color).withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            slide['icon'] as IconData,
                            size: 54,
                            color: slide['color'] as Color,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          slide['title'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          slide['desc'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(slides.length, (idx) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == idx ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == idx
                          ? AppColors.emerald
                          : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              // Currency Selector Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.defaultCurrencyPrompt,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    DropdownButton<String>(
                      value: _selectedCurrency,
                      underline: const SizedBox(),
                      dropdownColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                      items: [
                        DropdownMenuItem(value: 'IRT', child: Text(l10n.tomanDefault)),
                        DropdownMenuItem(value: 'IRR', child: Text(l10n.rialIran)),
                        DropdownMenuItem(value: 'USD', child: Text(l10n.dollarUs)),
                        DropdownMenuItem(value: 'EUR', child: Text(l10n.euroEu)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCurrency = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Language & Calendar Quick Selectors (BR-004)
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'fa', label: Text('فارسی', style: TextStyle(fontSize: 12))),
                        ButtonSegment(value: 'en', label: Text('English', style: TextStyle(fontSize: 12))),
                      ],
                      selected: {_selectedLanguage},
                      onSelectionChanged: (s) {
                        final lang = s.first;
                        setState(() {
                          _selectedLanguage = lang;
                          _selectedCalendar = lang == 'fa' ? 'jalali' : 'gregorian';
                          if (lang == 'fa' && _selectedCurrency == 'USD') {
                            _selectedCurrency = 'IRT';
                          } else if (lang == 'en' && _selectedCurrency == 'IRT') {
                            _selectedCurrency = 'USD';
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'jalali',
                          label: Text(_selectedLanguage == 'fa' ? 'شمسی' : 'Jalali', style: const TextStyle(fontSize: 12)),
                        ),
                        ButtonSegment(
                          value: 'gregorian',
                          label: Text(_selectedLanguage == 'fa' ? 'میلادی' : 'Gregorian', style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                      selected: {_selectedCalendar},
                      onSelectionChanged: (s) => setState(() => _selectedCalendar = s.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_currentPage < slides.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    _finishOnboarding();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: Text(
                  _currentPage == slides.length - 1
                      ? l10n.startHesabKetab
                      : l10n.nextStep,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
