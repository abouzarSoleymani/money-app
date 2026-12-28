import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/iranian_bank_utils.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../data/services/notification_service.dart';
import '../../widgets/bottom_sheets/new_account_sheet.dart';
import '../../widgets/bottom_sheets/add_contact_debt_sheet.dart';
import '../../widgets/bottom_sheets/new_savings_goal_sheet.dart';
import '../../widgets/bottom_sheets/add_asset_sheet.dart';
import '../../widgets/bottom_sheets/manage_categories_sheet.dart';
import '../../widgets/bottom_sheets/set_monthly_budget_sheet.dart';
import '../loans/loans_screen.dart';
import '../credit/credit_wallets_screen.dart';
import '../commitments/commitments_screen.dart';
import '../debt_planner/debt_planner_screen.dart';
import '../books/books_screen.dart';
import '../recurring/recurring_rules_screen.dart';
import 'backup_and_data_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showSetPinDialog(BuildContext context) {
    final l10n = context.l10n;
    final pinCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.pinLockTitle),
          content: Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: pinCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              obscureText: true,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: const InputDecoration(hintText: '••••'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (pinCtrl.text.length == 4) {
                  context.read<AuthProvider>().setPin(pinCtrl.text);
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.pinEnabled)),
                  );
                }
              },
              child: Text(l10n.confirmAndSave),
            ),
          ],
        );
      },
    );
  }

  void _manageAccountsDialog(BuildContext context) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Consumer<AppProvider>(
          builder: (context, provider, _) {
            final accounts = provider.accounts;
            final currency = provider.currencyName;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.manageBankAccounts,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                              ),
                              builder: (_) => const NewAccountSheet(),
                            );
                          },
                          icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.emerald),
                          tooltip: l10n.addNewAccount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (accounts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            l10n.noAccountsInBook,
                            style: TextStyle(
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: accounts.length,
                          separatorBuilder: (_, __) => Divider(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                          itemBuilder: (context, idx) {
                            final acc = accounts[idx];
                            final subText = acc.cardNumber != null && acc.cardNumber!.isNotEmpty
                                ? IranianBankUtils.formatCardNumber(acc.cardNumber!)
                                : (acc.iban != null && acc.iban!.isNotEmpty
                                    ? IranianBankUtils.formatIban(acc.iban!)
                                    : (acc.includeInTotal ? l10n.includedInBalance : l10n.excludedFromBalance));
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Color(acc.colorValue),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              title: Text(acc.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              subtitle: Text(
                                subText,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    CurrencyFormatter.formatAmount(acc.balance, currency: currency, usePersianDigits: isPersian),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: Color(acc.colorValue),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral, size: 20),
                                    onPressed: () => provider.deleteAccount(acc.id),
                                    tooltip: l10n.delete,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showExchangeRatesSheet(BuildContext context) {
    final provider = context.read<AppProvider>();
    final isFa = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseCurrency = provider.currency;
    final rates = provider.exchangeRates;
    final controllers = <String, TextEditingController>{
      for (final entry in rates.entries)
        if (entry.key != baseCurrency)
          entry.key: TextEditingController(text: entry.value.toString()),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isFa ? 'نرخ تبدیل ارزها نسبت به $baseCurrency' : 'Exchange Rates to $baseCurrency',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  ...controllers.entries.map((e) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(
                        controller: e.value,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: '1 ${e.key} = ? $baseCurrency'),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.white),
                    onPressed: () async {
                      for (final e in controllers.entries) {
                        final parsed = double.tryParse(CurrencyFormatter.toEnglishDigits(e.value.text.trim()));
                        if (parsed != null && parsed > 0) {
                          await provider.setExchangeRate(e.key, parsed);
                        }
                      }
                      if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isFa ? 'نرخ ارزها ذخیره و محاسبه شد.' : 'Exchange rates updated.'),
                            backgroundColor: AppColors.emerald,
                          ),
                        );
                      }
                    },
                    child: Text(isFa ? 'ذخیره نرخ‌ها' : 'Save Rates'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final auth = context.watch<AuthProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String backupSubtitle;
    if (provider.isGoogleDriveLinked) {
      final lastSync = provider.lastGoogleDriveBackupDate != null
          ? (provider.isJalaliCalendar
              ? JalaliDate.fromDateTime(provider.lastGoogleDriveBackupDate!).formatShort()
              : provider.lastGoogleDriveBackupDate!.toString().substring(0, 10))
          : l10n.notDoneYet;
      backupSubtitle = isPersian
          ? 'Google Drive متصل • آخرین بکاپ: $lastSync'
          : 'Google Drive linked • Last: $lastSync';
    } else {
      backupSubtitle = isPersian
          ? 'Google Drive، بکاپ محلی، رمزدار (.rkz) و خروجی CSV'
          : 'Google Drive, local JSON, encrypted (.rkz) & CSV';
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                l10n.settingsAndModules,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 18),

              // 1. Appearance, Language & Currency
              _buildSectionTitle(l10n.appearanceAndCurrency, isDark),
              _buildSettingsCard(isDark, [
                ListTile(
                  leading: Icon(
                    provider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.cyan,
                  ),
                  title: Text(l10n.darkModeTitle),
                  trailing: Switch(
                    value: provider.isDarkMode,
                    activeColor: AppColors.cyan,
                    onChanged: (_) => provider.toggleTheme(),
                  ),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: AppColors.emerald),
                  title: Text(l10n.language),
                  subtitle: Text(
                    provider.isPersian ? 'فارسی (Persian - RTL)' : 'English (LTR)',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: DropdownButton<String>(
                    value: provider.appLanguage,
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'fa', child: Text('🇮🇷 فارسی')),
                      DropdownMenuItem(value: 'en', child: Text('🇬🇧 English')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        provider.setLanguage(val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(val == 'fa' ? l10n.langChangedFa : l10n.langChangedEn)),
                        );
                      }
                    },
                  ),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_month_rounded, color: AppColors.emerald),
                  title: Text(l10n.calendarAndDate),
                  subtitle: Text(
                    provider.isJalaliCalendar ? l10n.jalaliFull : l10n.gregorianFull,
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: DropdownButton<String>(
                    value: provider.calendarType,
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(value: 'jalali', child: Text(l10n.calendarJalali)),
                      DropdownMenuItem(value: 'gregorian', child: Text(l10n.calendarGregorian)),
                    ],
                    onChanged: (val) {
                      if (val != null) provider.setCalendarType(val);
                    },
                  ),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.payments_outlined, color: AppColors.gold),
                  title: Text(l10n.defaultCurrencyTitle),
                  trailing: DropdownButton<String>(
                    value: provider.currency,
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(value: 'IRT', child: Text(l10n.toman)),
                      DropdownMenuItem(value: 'IRR', child: Text(l10n.rial)),
                      DropdownMenuItem(value: 'USD', child: Text(l10n.dollar)),
                      DropdownMenuItem(value: 'EUR', child: Text(l10n.euro)),
                    ],
                    onChanged: (val) {
                      if (val != null) provider.setCurrency(val);
                    },
                  ),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_exchange_rounded, color: AppColors.blue),
                  title: Text(isPersian ? 'نرخ تسعیر ارزهای هم‌زمان' : 'Multi-Currency Exchange Rates'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _showExchangeRatesSheet(context),
                ),
              ]),
              const SizedBox(height: 20),

              // 2. Accounts, Categories & Planning
              _buildSectionTitle(isPersian ? 'مدیریت حساب‌ها، دسته‌بندی و بودجه' : 'Accounts, Categories & Planning', isDark),
              _buildSettingsCard(isDark, [
                ListTile(
                  leading: const Icon(Icons.auto_stories_rounded, color: AppColors.emerald),
                  title: Text(l10n.manageMultiBook),
                  subtitle: Text(
                    '${l10n.activeBookLabel}: ${provider.activeBook.name}',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BooksScreen())),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.account_balance_rounded, color: AppColors.emerald),
                  title: Text(l10n.manageBankAccounts),
                  subtitle: Text(
                    '${CurrencyFormatter.formatDigits(provider.accounts.length, usePersianDigits: isPersian)} ${l10n.registeredAccounts}',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _manageAccountsDialog(context),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.category_rounded, color: AppColors.coral),
                  title: Text(l10n.manageCategories),
                  subtitle: Text(
                    '${CurrencyFormatter.formatDigits(provider.categories.length, usePersianDigits: isPersian)} ${l10n.expenseAndIncomeCategoriesSuffix}',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const ManageCategoriesSheet(),
                    );
                  },
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.speed_rounded, color: AppColors.gold),
                  title: Text(l10n.monthlyBudget),
                  subtitle: Text(
                    provider.monthlyBudget > 0
                        ? '${l10n.budgetLimit}: ${CurrencyFormatter.formatAmount(provider.monthlyBudget, currency: provider.currencyName, usePersianDigits: isPersian)}'
                        : l10n.setBudgetCardDesc,
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const SetMonthlyBudgetSheet(),
                    );
                  },
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.event_repeat_rounded, color: AppColors.violet),
                  title: Text(isPersian ? 'خریدهای آتی، یادآورها و قبوض دوره‌ای' : 'Planned Expenses & Recurring Bills'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecurringRulesScreen())),
                ),
              ]),
              const SizedBox(height: 20),

              // 3. Financial Tools & Wealth
              _buildSectionTitle(isPersian ? 'تسهیلات، بدهی و دارایی‌ها' : 'Loans, Debts & Wealth', isDark),
              _buildSettingsCard(isDark, [
                ListTile(
                  leading: const Icon(Icons.account_balance_outlined, color: AppColors.violet),
                  title: Text(l10n.loansAndAprTitle),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoansScreen())),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.credit_score_rounded, color: AppColors.emerald),
                  title: Text(isPersian ? 'کیف پول‌های اعتباری (اسنپ‌پی، دیجی‌پی، ...)' : 'Credit Wallets (BNPL)'),
                  subtitle: Text(
                    isPersian ? 'مدیریت سقف اعتبار، اقساط ۴ماهه و تسویه ماهانه' : 'Manage BNPL limits & installments',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreditWalletsScreen())),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.assignment_turned_in_rounded, color: AppColors.cyan),
                  title: Text(isPersian ? 'اقساط و تعهدات' : 'Installments & Commitments'),
                  subtitle: Text(
                    isPersian ? 'بیمه، خرید قسطی، صندوق خانگی و قراردادها' : 'Insurance, purchases, family funds & contracts',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CommitmentsScreen())),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.snowing, color: AppColors.cyan),
                  title: Text(l10n.debtSnowballSimulator),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DebtPlannerScreen())),
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.people_rounded, color: AppColors.violet),
                  title: Text(l10n.contactsAndDebts),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const AddContactDebtSheet(),
                    );
                  },
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.stars_rounded, color: AppColors.gold),
                  title: Text(l10n.savingsGoalsAndFunds),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const NewSavingsGoalSheet(),
                    );
                  },
                ),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.diamond_rounded, color: AppColors.gold),
                  title: Text(l10n.assetsGoldCrypto),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const AddAssetSheet(),
                    );
                  },
                ),
              ]),
              const SizedBox(height: 20),

              // 4. Security & Reminders
              _buildSectionTitle('${l10n.security} • ${l10n.notificationsAndDueReminders}', isDark),
              _buildSettingsCard(isDark, [
                ListTile(
                  leading: const Icon(Icons.pin_rounded, color: AppColors.violet),
                  title: Text(l10n.pinLockTitle),
                  subtitle: Text(
                    auth.isPinEnabled ? l10n.pinCodeActive : l10n.disabled,
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: Switch(
                    value: auth.isPinEnabled,
                    activeColor: AppColors.violet,
                    onChanged: (val) {
                      if (val) {
                        _showSetPinDialog(context);
                      } else {
                        auth.removePin();
                      }
                    },
                  ),
                ),
                if (auth.isPinEnabled) ...[
                  Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                  ListTile(
                    leading: const Icon(Icons.fingerprint_rounded, color: AppColors.violet),
                    title: Text(l10n.fingerprintUnlock),
                    trailing: Switch(
                      value: auth.isBiometricEnabled,
                      activeColor: AppColors.violet,
                      onChanged: (val) => auth.toggleBiometrics(val),
                    ),
                  ),
                ],
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded, color: AppColors.gold),
                  title: Text(l10n.enableLoanNotifications),
                  subtitle: Text(
                    provider.isLoanNotificationEnabled ? l10n.loanDueReminderActive : l10n.disabled,
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  value: provider.isLoanNotificationEnabled,
                  activeColor: AppColors.gold,
                  onChanged: (val) => provider.setLoanNotificationsEnabled(val),
                ),
                if (provider.isLoanNotificationEnabled) ...[
                  Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                  ListTile(
                    leading: const Icon(Icons.timelapse_rounded, color: AppColors.gold),
                    title: Text(l10n.notificationLeadDays),
                    trailing: DropdownButton<int>(
                      value: provider.loanNotificationLeadDays,
                      dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(value: 0, child: Text(l10n.leadDaySameDay)),
                        DropdownMenuItem(value: 1, child: Text(l10n.leadDay1)),
                        DropdownMenuItem(value: 2, child: Text(l10n.leadDay2)),
                        DropdownMenuItem(value: 3, child: Text(l10n.leadDay3)),
                        DropdownMenuItem(value: 5, child: Text(l10n.leadDay5)),
                        DropdownMenuItem(value: 7, child: Text(l10n.leadDay7)),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          provider.setLoanNotificationLeadDays(val);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.reminderSetToast(CurrencyFormatter.formatDigits(val, usePersianDigits: isPersian)))),
                          );
                        }
                      },
                    ),
                  ),
                ],
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
                ListTile(
                  leading: const Icon(Icons.notification_add_rounded, color: AppColors.emerald),
                  title: Text(isPersian ? 'ارسال اعلان تستی' : 'Send Test Notification'),
                  subtitle: Text(
                    isPersian ? 'بررسی دریافت نوتیفیکیشن و مجوز اعلان گوشی' : 'Verify OS notification delivery and permissions',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.send_rounded, size: 18, color: AppColors.emerald),
                  onTap: () async {
                    final ok = await NotificationService.instance.showTestNotification(isPersian: isPersian);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? (isPersian ? 'اعلان تستی به نوار اعلان گوشی ارسال شد' : 'Test notification sent')
                              : (isPersian ? 'مجوز ارسال اعلان داده نشد یا در این محیط پشتیبانی نمی‌شود' : 'Notification permission denied or unsupported'),
                        ),
                      ),
                    );
                  },
                ),
              ]),
              const SizedBox(height: 20),

              // 5. Backup, Cloud Sync & Data Management Sub-menu
              _buildSectionTitle(isPersian ? 'پشتیبان‌گیری و داده‌ها' : 'Backup & Data', isDark),
              _buildSettingsCard(isDark, [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.cloud_sync_rounded, color: AppColors.blue, size: 22),
                  ),
                  title: Text(
                    isPersian ? 'پشتیبان‌گیری، بازیابی و خروجی داده‌ها' : 'Backup, Restore & Data Export',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Text(
                    backupSubtitle,
                    style: TextStyle(fontSize: 11, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BackupAndDataScreen()),
                    );
                  },
                ),
              ]),
              const SizedBox(height: 24),

              // About Footer
              Center(
                child: Column(
                  children: [
                    Text(
                      l10n.appVersionLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.appFooterDesc,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8, start: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(bool isDark, List<Widget> children) {
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(children: children),
    );
  }
}
