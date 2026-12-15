import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/app_provider.dart';
import '../home/home_screen.dart';
import '../transactions/transactions_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/bottom_sheets/new_transaction_sheet.dart';

class MainNavigationScreen extends StatefulWidget {
  final bool startTour;
  const MainNavigationScreen({super.key, this.startTour = false});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late bool _showTour;
  int _tourStep = 0;

  @override
  void initState() {
    super.initState();
    _showTour = widget.startTour;
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  void _openNewTransactionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const NewTransactionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final isPersian = context.watch<AppProvider>().isPersian;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;
    final isTablet = width >= 600 && width < 900;

    final List<Widget> pages = [
      HomeScreen(onNavigateTab: _onTabSelected),
      const TransactionsScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];

    final tourSteps = <Map<String, dynamic>>[
      {
        'tab': 0,
        'title': isPersian ? '۱. کارت موجودی و حریم خصوصی' : '1. Master Balance & Privacy',
        'desc': isPersian ? 'در بالای داشبورد مجموع نقدینگی و ارزش خالص دارایی‌ها نمایش داده می‌شود و با آیکون چشم می‌توانید مبالغ را مخفی کنید.' : 'View total liquid balance and net worth, and toggle visibility with the eye icon.',
      },
      {
        'tab': 0,
        'title': isPersian ? '۲. دفترهای مالی چندگانه' : '2. Multi-Book Ledgers',
        'desc': isPersian ? 'می‌توانید حساب شخصی، دفتر کاری یا پروژه‌های جداگانه بسازید و داده‌ها را کاملاً ایزوله نگه دارید.' : 'Create separate personal and business ledgers with isolated balances and records.',
      },
      {
        'tab': 0,
        'title': isPersian ? '۳. ثبت سریع تراکنش (+)' : '3. Quick Transaction (+)',
        'desc': isPersian ? 'با دکمه + در پایین صفحه، هزینه، درآمد، انتقال بین حساب یا تسویه بدهی را با تبدیل حروفی مبلغ ثبت کنید.' : 'Tap + to log expenses, income, transfers, or debt repayments in seconds.',
      },
      {
        'tab': 1,
        'title': isPersian ? '۴. تقویم جلالی و فهرست تراکنش‌ها' : '4. Solar Calendar & Journal',
        'desc': isPersian ? 'تراکنش‌های هر روز را روی تقویم شمسی یا میلادی ببینید و با جستجو و فیلتر سریع به آن‌ها دسترسی داشته باشید.' : 'Inspect daily cashflow on the Jalali/Gregorian calendar with instant search & filters.',
      },
      {
        'tab': 2,
        'title': isPersian ? '۵. گزارش‌ها، نمودار و خروجی PDF' : '5. Analytics & PDF Export',
        'desc': isPersian ? 'تغییر ماه‌به‌ماه، سهم دسته‌بندی هزینه/درآمد، نمای جدول و خروجی PDF را در بخش گزارش‌ها بررسی کنید.' : 'Track month-over-month deltas, category shares, table view, and export PDF summaries.',
      },
      {
        'tab': 0,
        'title': isPersian ? '۶. وام‌ها، جدول استهلاک و شبیه‌ساز بدهی' : '6. Loans & Debt Simulator',
        'desc': isPersian ? 'نرخ سود واقعی وام را محاسبه کنید، اقساط را در جدول استهلاک تیک بزنید و تسویه بدهی به روش گلوله‌برفی/بهمن را شبیه‌سازی کنید.' : 'Compute implied APR, check off amortization installments, and simulate Snowball vs Avalanche.',
      },
      {
        'tab': 3,
        'title': isPersian ? '۷. قبوض تکرارشونده و نرخ ارزها' : '7. Recurring Bills & Exchange Rates',
        'desc': isPersian ? 'تراکنش‌های ماهانه خودکار، نرخ تسعیر ارزهای هم‌زمان و یادآور اقساط را از تنظیمات مدیریت کنید.' : 'Configure recurring rules, multi-currency rates, and installment due reminders.',
      },
      {
        'tab': 3,
        'title': isPersian ? '۸. بکاپ محلی، رمزدار (.rkz) و Google Drive' : '8. Local, .rkz & Google Drive Backup',
        'desc': isPersian ? 'از داده‌های خود روی حافظه گوشی، فایل رمزدار .rkz، خروجی CSV یا Google Drive نسخه پشتیبان بگیرید.' : 'Back up locally to phone storage, encrypted .rkz archives, CSV, or Google Drive.',
      },
    ];

    final contentBody = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isDesktop ? 1120 : (isTablet ? 760 : double.infinity)),
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Stack(
        children: [
          if (isDesktop)
            Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _onTabSelected,
                  extended: width >= 1150,
                  backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  indicatorColor: AppColors.emerald.withOpacity(0.18),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: FloatingActionButton.extended(
                      heroTag: 'desktop_new_tx_fab',
                      onPressed: _openNewTransactionSheet,
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.add_rounded),
                      label: width >= 1150 ? Text(l10n.newTransaction) : const SizedBox.shrink(),
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.dashboard_outlined),
                      selectedIcon: const Icon(Icons.dashboard_rounded, color: AppColors.emerald),
                      label: Text(l10n.dashboard),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.calendar_month_outlined),
                      selectedIcon: const Icon(Icons.calendar_month_rounded, color: AppColors.emerald),
                      label: Text(l10n.transactions),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.analytics_outlined),
                      selectedIcon: const Icon(Icons.analytics_rounded, color: AppColors.emerald),
                      label: Text(l10n.analytics),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings_rounded, color: AppColors.emerald),
                      label: Text(l10n.settings),
                    ),
                  ],
                ),
                VerticalDivider(width: 1, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                Expanded(child: contentBody),
              ],
            )
          else
            contentBody,

          // 8-Step Interactive Guided Tour Overlay (RTE-005 STATE-010)
          if (_showTour)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.55),
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.emerald, width: 1.5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tourSteps[_tourStep]['title'] as String,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.emerald),
                            ),
                            Text(
                              '${CurrencyFormatter.formatDigits(_tourStep + 1, usePersianDigits: isPersian)} / ${CurrencyFormatter.formatDigits(tourSteps.length, usePersianDigits: isPersian)}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tourSteps[_tourStep]['desc'] as String,
                          style: const TextStyle(fontSize: 13, height: 1.5),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () => setState(() => _showTour = false),
                              child: Text(isPersian ? 'رد کردن آموزش' : 'Skip Tour'),
                            ),
                            Row(
                              children: [
                                if (_tourStep > 0)
                                  TextButton(
                                    onPressed: () {
                                      final prev = _tourStep - 1;
                                      setState(() {
                                        _tourStep = prev;
                                        _currentIndex = tourSteps[prev]['tab'] as int;
                                      });
                                    },
                                    child: Text(isPersian ? 'قبلی' : 'Prev'),
                                  ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
                                  onPressed: () {
                                    if (_tourStep < tourSteps.length - 1) {
                                      final next = _tourStep + 1;
                                      setState(() {
                                        _tourStep = next;
                                        _currentIndex = tourSteps[next]['tab'] as int;
                                      });
                                    } else {
                                      setState(() {
                                        _showTour = false;
                                        _currentIndex = 0;
                                      });
                                    }
                                  },
                                  child: Text(
                                    _tourStep < tourSteps.length - 1
                                        ? (isPersian ? 'مرحله بعد' : 'Next')
                                        : (isPersian ? 'شروع' : 'Finish'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: isDesktop
          ? null
          : FloatingActionButton(
              onPressed: _openNewTransactionSheet,
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              elevation: isDark ? 6 : 4,
              shape: const CircleBorder(),
              child: const Icon(Icons.add_rounded, size: 32),
            ),
      floatingActionButtonLocation: isDesktop ? null : FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: isDesktop
          ? null
          : Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.4)
                  : const Color(0xFF0F172A).withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: BottomAppBar(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            surfaceTintColor: Colors.transparent,
            shape: const CircularNotchedRectangle(),
            notchMargin: 8.0,
            elevation: 0,
            padding: EdgeInsets.zero,
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.dashboard_rounded,
                  label: l10n.dashboard,
                  index: 0,
                  isDark: isDark,
                ),
                _buildNavItem(
                  icon: Icons.calendar_month_rounded,
                  label: l10n.transactions,
                  index: 1,
                  isDark: isDark,
                ),
                const SizedBox(width: 48), // Gap for the center notched FAB
                _buildNavItem(
                  icon: Icons.analytics_rounded,
                  label: l10n.analytics,
                  index: 2,
                  isDark: isDark,
                ),
                _buildNavItem(
                  icon: Icons.settings_rounded,
                  label: l10n.settings,
                  index: 3,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isSelected = _currentIndex == index;
    final unselectedColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return InkWell(
      onTap: () => _onTabSelected(index),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.emerald.withOpacity(0.18) : AppColors.emerald.withOpacity(0.12))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.emerald : unselectedColor,
              size: 23,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? AppColors.emerald : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
