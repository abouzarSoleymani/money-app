import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/data/services/local_backup_service.dart';
import 'package:hesab_ketab/providers/auth_provider.dart';
import 'package:hesab_ketab/core/constants/default_categories.dart';
import 'package:hesab_ketab/core/utils/icon_helper.dart';
import 'package:hesab_ketab/core/utils/iranian_bank_utils.dart';
import 'package:hesab_ketab/core/utils/jalali_engine.dart';
import 'package:hesab_ketab/core/utils/currency_formatter.dart';
import 'package:hesab_ketab/core/utils/financial_math.dart';
import 'package:hesab_ketab/core/utils/crypto_utils.dart';
import 'package:hesab_ketab/core/utils/export_utils.dart';
import 'package:hesab_ketab/data/models/recurring_rule_model.dart';
import 'package:hesab_ketab/data/models/transaction_model.dart';
import 'package:hesab_ketab/data/services/google_drive_service.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/data/models/loan_model.dart';
import 'package:hesab_ketab/data/models/account_model.dart';
import 'package:hesab_ketab/data/models/category_model.dart';
import 'package:hesab_ketab/data/models/planned_expense_model.dart';
import 'package:hesab_ketab/l10n/app_localizations.dart';
import 'package:hesab_ketab/providers/app_provider.dart';
import 'package:hesab_ketab/presentation/screens/loans/loans_screen.dart';
import 'package:hesab_ketab/presentation/screens/settings/settings_screen.dart';
import 'package:hesab_ketab/presentation/screens/settings/backup_and_data_screen.dart';
import 'package:hesab_ketab/presentation/widgets/bottom_sheets/new_account_sheet.dart';
import 'package:hesab_ketab/presentation/widgets/app_date_picker_dialog.dart';
import 'package:hesab_ketab/presentation/widgets/monthly_breakdown_sheet.dart';


void main() {
  group('Jalali Calendar Engine Tests', () {
    test('Leap year detection for Jalali 33-year cycle', () {
      expect(JalaliDate.isLeapYear(1399), isTrue);
      expect(JalaliDate.isLeapYear(1400), isFalse);
      expect(JalaliDate.isLeapYear(1401), isFalse);
      expect(JalaliDate.isLeapYear(1402), isFalse);
      expect(JalaliDate.isLeapYear(1403), isTrue);
    });

    test('Month days calculation', () {
      expect(JalaliDate.daysInMonth(1403, 1), 31);
      expect(JalaliDate.daysInMonth(1403, 6), 31);
      expect(JalaliDate.daysInMonth(1403, 7), 30);
      expect(JalaliDate.daysInMonth(1403, 11), 30);
      expect(JalaliDate.daysInMonth(1403, 12), 30); // Leap year 1403
      expect(JalaliDate.daysInMonth(1402, 12), 29); // Normal year 1402
    });

    test('Bijective Gregorian to Jalali and back conversion', () {
      final greg = DateTime(2024, 3, 20); // 1 Farvardin 1403 (Nowruz)
      final jalali = JalaliDate.fromDateTime(greg);
      expect(jalali.year, 1403);
      expect(jalali.month, 1);
      expect(jalali.day, 1);

      final backToGreg = jalali.toDateTime();
      expect(backToGreg.year, 2024);
      expect(backToGreg.month, 3);
      expect(backToGreg.day, 20);
    });
  });

  group('Financial Math Tests (No Mocking)', () {
    test('Implied APR Bisection Solver calculates exact loan interest rate', () {
      // 100M loan, 36 months, 3.6M monthly installment
      final apr = FinancialMath.calculateImpliedApr(
        principal: 100000000,
        monthlyPayment: 3600000,
        months: 36,
      );
      // Stated approx 18-19% APR
      expect(apr, greaterThan(17.0));
      expect(apr, lessThan(20.0));
    });

    test('Amortization schedule generates correct number of rows and balances', () {
      final schedule = FinancialMath.generateAmortizationSchedule(
        principal: 12000000,
        monthlyPayment: 1100000,
        aprPercent: 18.0,
        months: 12,
      );
      expect(schedule.length, 12);
      expect(schedule.last.remainingBalance, closeTo(0.0, 1.0));
    });

    test('Debt Payoff Simulator (Snowball vs Avalanche)', () {
      final debts = [
        const DebtItem(id: 'd1', name: 'قرض به رضا', balance: 4000000, minPayment: 500000, apr: 0.0),
        const DebtItem(id: 'd2', name: 'وام بانکی', balance: 20000000, minPayment: 1200000, apr: 21.0),
      ];

      final snowball = FinancialMath.simulateDebtPayoff(
        debts: debts,
        extraMonthlyBudget: 1000000,
        strategy: DebtStrategy.snowball,
      );

      final avalanche = FinancialMath.simulateDebtPayoff(
        debts: debts,
        extraMonthlyBudget: 1000000,
        strategy: DebtStrategy.avalanche,
      );

      expect(snowball.totalMonths, greaterThan(0));
      expect(avalanche.totalMonths, greaterThan(0));
      // Avalanche saves more or equal interest compared to snowball
      expect(avalanche.totalInterestPaid, lessThanOrEqualTo(snowball.totalInterestPaid + 0.01));
    });

    test('Month-end spending forecast engine', () {
      final forecast = FinancialMath.calculateMonthEndForecast(
        incomeSoFar: 30000000,
        fixedExpensesTotal: 4000000,
        variableExpensesSoFar: 10000000,
        currentDayOfMonth: 10,
        totalDaysInMonth: 30,
      );

      expect(forecast.dailyVariableBurnRate, 1000000.0);
      expect(forecast.remainingDays, 20);
      expect(forecast.projectedVariableExpenses, 20000000.0);
      expect(forecast.totalProjectedExpenses, 34000000.0);
      expect(forecast.status, ForecastStatus.deficit);
    });
  });

  group('Currency Formatter Tests', () {
    test('Converts English to Persian digits and formats with commas', () {
      final formatted = CurrencyFormatter.formatAmount(12500000, currency: 'تومان');
      expect(formatted, contains('۱۲,۵۰۰,۰۰۰'));
      expect(formatted, contains('تومان'));
    });

    test('Parses Persian digits input back to double', () {
      final parsed = CurrencyFormatter.parseAmount('۱۲,۵۰۰,۰۰۰');
      expect(parsed, 12500000.0);
    });

    test('formatDigits formats non-monetary numbers (years/counts) without commas', () {
      expect(CurrencyFormatter.formatDigits(1405, usePersianDigits: true), '۱۴۰۵');
      expect(CurrencyFormatter.formatDigits(2026, usePersianDigits: true), '۲۰۲۶');
      expect(CurrencyFormatter.formatDigits(2026, usePersianDigits: false), '2026');
      expect(CurrencyFormatter.formatNumber(1405, usePersianDigits: true), '۱,۴۰۵');
    });
  });

  group('Crypto Utils Tests', () {
    test('PIN hashing and verification', () {
      final hash = CryptoUtils.hashPin('1234');
      expect(CryptoUtils.verifyPin('1234', hash), isTrue);
      expect(CryptoUtils.verifyPin('4321', hash), isFalse);
    });
  });

  group('Google Drive Backup Model Tests', () {
    test('Frequency id, label, interval and fromString parsing', () {
      expect(GoogleDriveBackupFrequency.off.id, 'off');
      expect(GoogleDriveBackupFrequency.off.labelFa, 'غیرفعال');
      expect(GoogleDriveBackupFrequency.off.interval, isNull);

      expect(GoogleDriveBackupFrequency.daily.id, 'daily');
      expect(GoogleDriveBackupFrequency.daily.labelFa, 'روزانه');
      expect(GoogleDriveBackupFrequency.daily.interval?.inDays, 1);

      expect(GoogleDriveBackupFrequency.weekly.id, 'weekly');
      expect(GoogleDriveBackupFrequency.weekly.labelFa, 'هفتگی');
      expect(GoogleDriveBackupFrequency.weekly.interval?.inDays, 7);

      expect(GoogleDriveBackupFrequency.monthly.id, 'monthly');
      expect(GoogleDriveBackupFrequency.monthly.labelFa, 'ماهانه');
      expect(GoogleDriveBackupFrequency.monthly.interval?.inDays, 30);

      expect(GoogleDriveBackupFrequencyExt.fromString('daily'), GoogleDriveBackupFrequency.daily);
      expect(GoogleDriveBackupFrequencyExt.fromString('weekly'), GoogleDriveBackupFrequency.weekly);
      expect(GoogleDriveBackupFrequencyExt.fromString('monthly'), GoogleDriveBackupFrequency.monthly);
      expect(GoogleDriveBackupFrequencyExt.fromString('invalid'), GoogleDriveBackupFrequency.off);
    });
  });

  group('Loan Model Lifecycle Tests', () {
    test('Calculates remaining installments, remaining amount and progress', () {
      final loan = LoanModel(
        id: 'test_loan_1',
        bookId: 'default',
        name: 'وام مسکن',
        principal: 120000000,
        totalInstallments: 12,
        paidInstallments: 4,
        installmentAmount: 11000000,
        calculatedImpliedApr: 18.0,
        startDate: DateTime(2024, 1, 1),
        dueDay: 15,
      );

      expect(loan.remainingInstallments, 8);
      expect(loan.totalPaidSoFar, 44000000);
      expect(loan.remainingDebt, 88000000);
      expect(loan.progressRatio, closeTo(4 / 12, 0.001));
      expect(loan.isFullyPaid, isFalse);

      final completedLoan = loan.copyWith(paidInstallments: 12);
      expect(completedLoan.remainingInstallments, 0);
      expect(completedLoan.remainingDebt, 0);
      expect(completedLoan.progressRatio, 1.0);
      expect(completedLoan.isFullyPaid, isTrue);
    });

    test('Calculates nextDueDate based on dueDay', () {
      final loan = LoanModel(
        id: 'test_loan_2',
        bookId: 'default',
        name: 'وام خودرو',
        principal: 50000000,
        totalInstallments: 10,
        paidInstallments: 0,
        installmentAmount: 5500000,
        calculatedImpliedApr: 15.0,
        startDate: DateTime(2024, 1, 1),
        dueDay: 20,
      );

      expect(loan.nextDueDate.day, 20);
      expect(loan.endDate.isAfter(loan.startDate), isTrue);
    });

    test('setLoanPaidInstallments toggles and clamps paid installments cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);
      final loan = LoanModel(
        id: 'loan_toggle_1',
        bookId: provider.activeBookId,
        name: 'وام آزمایشی',
        principal: 60000000,
        totalInstallments: 6,
        paidInstallments: 1,
        installmentAmount: 10500000,
        calculatedImpliedApr: 18.0,
        startDate: DateTime(2026, 1, 1),
        dueDay: 10,
      );
      await provider.addLoan(loan);

      await provider.setLoanPaidInstallments(loan.id, 4);
      expect(provider.loans.firstWhere((l) => l.id == loan.id).paidInstallments, 4);

      await provider.setLoanPaidInstallments(loan.id, 3);
      expect(provider.loans.firstWhere((l) => l.id == loan.id).paidInstallments, 3);

      await provider.setLoanPaidInstallments(loan.id, 99);
      expect(provider.loans.firstWhere((l) => l.id == loan.id).paidInstallments, 6);

      await provider.setLoanPaidInstallments(loan.id, -5);
      expect(provider.loans.firstWhere((l) => l.id == loan.id).paidInstallments, 0);
    });

    test('LoanModel jalaliEndDate and Gregorian endDate align with final installment and clamp month days', () {
      // 1405/01/01 (2026-03-21), 12 installments, dueDay = 15 -> 12th installment is 1405/12/15
      final start = JalaliDate(1405, 1, 1).toDateTime();
      final loan = LoanModel(
        id: 'loan_end_1',
        name: 'وام تست',
        principal: 120000000,
        totalInstallments: 12,
        installmentAmount: 11000000,
        calculatedImpliedApr: 18.0,
        startDate: start,
        dueDay: 15,
      );
      expect(loan.jalaliEndDate, '1405/12/15');

      // Gregorian February clamping: start 2026-01-10, 2 installments, dueDay = 30 -> 2026-02-28
      final febLoan = LoanModel(
        id: 'loan_end_2',
        name: 'Feb Clamp',
        principal: 20000000,
        totalInstallments: 2,
        installmentAmount: 10000000,
        calculatedImpliedApr: 0.0,
        startDate: DateTime(2026, 1, 10),
        dueDay: 30,
      );
      expect(febLoan.endDate, DateTime(2026, 2, 28));

      // When dueDay < startDate.day, 1st installment shifts to next month so it is never before startDate
      final midMonthStart = JalaliDate(1405, 9, 23).toDateTime();
      final shiftedLoan = LoanModel(
        id: 'loan_end_3',
        name: 'وام میانه ماه',
        principal: 120000000,
        totalInstallments: 12,
        installmentAmount: 11000000,
        calculatedImpliedApr: 18.0,
        startDate: midMonthStart,
        dueDay: 5,
      );
      expect(shiftedLoan.jalaliNextDueDate, '1405/10/05');
      expect(shiftedLoan.jalaliEndDate, '1406/09/05');
    });
  });

  group('Local Phone Backup & Restore Scenarios', () {
    test('LocalBackupService saves, lists newest-first, loads via GoogleDriveService preview, and deletes', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);
      final tempRoot = await Directory.systemTemp.createTemp('hk_local_backup_test_');

      try {
        final localService = LocalBackupService(baseDirProvider: () async => tempRoot);
        final backupJson = provider.exportBackup();

        final saved = await localService.saveBackupToLocalArchive(backupJson);
        expect(saved.fileName, startsWith('hesabketab_local_'));
        expect(saved.fileName, endsWith('.json'));
        expect(saved.sizeBytes, greaterThan(0));
        expect(await File(saved.filePath).exists(), isTrue);

        final listed = await localService.listLocalBackups();
        expect(listed.length, 1);
        expect(listed.first.fileName, saved.fileName);

        final driveService = GoogleDriveService(storage.prefs);
        final preview = await driveService.loadBackupFromFilePath(saved.filePath);
        expect(preview.success, isTrue);
        expect(preview.payload, isNotNull);
        expect(preview.previewStats?['checksum'], isNotNull);

        final deleted = await localService.deleteLocalBackup(saved.filePath);
        expect(deleted, isTrue);
        expect(await localService.listLocalBackups(), isEmpty);
      } finally {
        if (await tempRoot.exists()) {
          await tempRoot.delete(recursive: true);
        }
      }
    });

    test('StorageService.importBackup & parseAndValidateBackupContent reject tampered checksum and invalid inner data', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final driveService = GoogleDriveService(storage.prefs);

      // Tampered inner data must fail checksum verification
      final exported = storage.exportBackup();
      final tamperedData = exported.replaceFirst('book_default', 'book_tampered');
      expect(storage.importBackup(tamperedData), isFalse);
      expect(driveService.parseAndValidateBackupContent(tamperedData).success, isFalse);

      // Invalid inner data (non-JSON string with matching checksum) must also fail
      final badInner = '{"app":"HesabKetab","data":"not_a_json_object","checksum":"${CryptoUtils.calculateChecksum("not_a_json_object")}"}';
      expect(storage.importBackup(badInner), isFalse);
      expect(driveService.parseAndValidateBackupContent(badInner).success, isFalse);

      // Valid round-trip preserves settings and reloads AuthProvider without locking
      final auth = AuthProvider(storage);
      await auth.setPin('1234');
      final fullBackup = storage.exportBackup();
      await auth.removePin();
      expect(auth.isPinEnabled, isFalse);

      expect(storage.importBackup(fullBackup), isTrue);
      auth.reloadSettings();
      expect(auth.isPinEnabled, isTrue);
      expect(auth.isLocked, isFalse);
    });
  });

  group('WRE Parity Features: Exchange Rates, Recurring Bills, Verbal Words, CSV/PDF/.rkz', () {
    test('Multi-currency exchange rates convert foreign accounts into totalLiquidBalance', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      final initialBase = provider.totalLiquidBalance;
      await provider.addAccount(
        AccountModel(
          id: 'acc_usd_1',
          name: 'حساب دلاری',
          type: AccountType.bankCard,
          balance: 100.0,
          currency: 'USD',
          colorValue: 0xFF3FBC99,
          bookId: provider.activeBookId,
        ),
      );
      // Default USD rate to IRT is 60,000 => +6,000,000
      expect(provider.totalLiquidBalance, closeTo(initialBase + 6000000.0, 0.01));

      await provider.setExchangeRate('USD', 70000.0);
      expect(provider.totalLiquidBalance, closeTo(initialBase + 7000000.0, 0.01));
    });

    test('Recurring rules engine materializes due rules, respects pause toggle, and updates account balance', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);
      final targetAcc = provider.accounts.first;
      final beforeBal = targetAcc.balance;

      final dueRule = RecurringRuleModel(
        id: 'rec_due_1',
        title: 'اینترنت ماهانه',
        amount: 250000,
        type: TransactionType.expense,
        frequency: RecurrenceFrequency.monthly,
        dayOfMonth: 1,
        accountId: targetAcc.id,
        categoryId: 'cat_bills',
        lastTriggerDate: DateTime(2026, 1, 1),
        isActive: true,
        bookId: provider.activeBookId,
      );
      await provider.addRecurringRule(dueRule);

      final created = await provider.processDueRecurringRules(now: DateTime(2026, 2, 5));
      expect(created, 1);
      expect(provider.accounts.firstWhere((a) => a.id == targetAcc.id).balance, beforeBal - 250000);

      // Pausing prevents further materialization
      await provider.toggleRecurringRule(dueRule.id);
      final createdWhilePaused = await provider.processDueRecurringRules(now: DateTime(2026, 4, 5));
      expect(createdWhilePaused, 0);
    });

    test('CurrencyFormatter.numberToPersianWords converts numbers accurately', () {
      expect(CurrencyFormatter.numberToPersianWords(0), 'صفر تومان');
      expect(CurrencyFormatter.numberToPersianWords(250000), 'دویست و پنجاه هزار تومان');
      expect(CurrencyFormatter.numberToPersianWords(1500000), 'یک میلیون و پانصد هزار تومان');
    });

    test('ExportUtils generates valid CSV, PDF 1.4, and authenticated .rkz encrypted backups', () {
      final txs = [
        TransactionModel(
          id: 'tx_1',
          type: TransactionType.expense,
          amount: 120000,
          accountId: 'acc_1',
          categoryId: 'cat_food',
          date: DateTime(2026, 3, 21),
          jalaliDate: '1405/01/01',
          description: 'ناهار, رستوران',
        ),
      ];
      final csv = ExportUtils.generateTransactionsCsv(
        transactions: txs,
        accounts: [AccountModel(id: 'acc_1', name: 'ملت', type: AccountType.bankCard, balance: 500000, colorValue: 0xFF3FBC99)],
        categories: const [],
        isJalali: true,
        isPersian: true,
      );
      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv, contains('1405/01/01'));
      expect(csv, contains('"ناهار, رستوران"'));

      final pdfBytes = ExportUtils.generateSummaryPdf(
        title: 'Monthly Report',
        periodLabel: 'This Month',
        totalIncome: 1000000,
        totalExpense: 400000,
        netSavings: 600000,
        savingsRate: 60.0,
        currencyCode: 'IRT',
        topCategories: const [MapEntry('Food', 400000)],
      );
      final pdfText = String.fromCharCodes(pdfBytes);
      expect(pdfText.startsWith('%PDF-1.4'), isTrue);
      expect(pdfText.endsWith('%%EOF'), isTrue);

      const sampleJson = '{"app":"HesabKetab","data":{"accounts":[]}}';
      final rkz = ExportUtils.encryptBackupRkz(sampleJson, 'MySecret123', iterations: 1000);
      expect(ExportUtils.decryptBackupRkz(rkz, 'MySecret123'), sampleJson);
      expect(ExportUtils.decryptBackupRkz(rkz, 'WrongPassword'), isNull);
      final tampered = rkz.replaceFirst('"rkz-v1"', '"rkz-v2"');
      expect(ExportUtils.decryptBackupRkz(tampered, 'MySecret123'), isNull);
    });
  });

  group('Official AppLocalizations & ARB Tests', () {
    test('AppLocalizations loads correct Persian and English translations', () async {
      final fa = await AppLocalizations.delegate.load(const Locale('fa'));
      expect(fa.settings, 'تنظیمات');
      expect(fa.dashboard, 'داشبورد');
      expect(fa.totalBalance, 'موجودی کل نقد');
      expect(fa.bookSwitchedToast('دفتر اصلی'), 'دفتر مالی به «دفتر اصلی» تغییر یافت.');

      final en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(en.settings, 'Settings');
      expect(en.dashboard, 'Dashboard');
      expect(en.totalBalance, 'Total Liquid Balance');
      expect(en.bookSwitchedToast('Main Book'), 'Ledger switched to "Main Book".');
    });

    test('Supported locales include fa and en', () {
      expect(AppLocalizations.supportedLocales.contains(const Locale('fa')), isTrue);
      expect(AppLocalizations.supportedLocales.contains(const Locale('en')), isTrue);
    });
  });

  group('Type-Safe Official AppLocalizations Tests', () {
    test('Loads Persian translations properly', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
      expect(l10n.settings, 'تنظیمات');
      expect(l10n.amortizationSchedule, 'جدول استهلاک وام');
      expect(l10n.cloudBackup, 'پشتیبان‌گیری ابری گوگل درایو');
    });

    test('Loads English translations properly', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(l10n.settings, 'Settings');
      expect(l10n.amortizationSchedule, 'Amortization Schedule');
      expect(l10n.cloudBackup, 'Google Drive Cloud Backup');
    });

    test('ICU parameterized translations format properly', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
      expect(l10n.deletePersonConfirm('علی'), 'آیا از حذف طرف‌حساب «علی» مطمئن هستید؟');
      expect(l10n.googleConnectedToast('test@gmail.com'), 'حساب گوگل test@gmail.com با موفقیت متصل شد');
    });
  });


  group('Google Drive Backup Payload & Verification Tests', () {
    test('Backup payload integrity checksum matches content', () {
      const samplePayload = '{"accounts":[],"transactions":[],"bookId":"book_default"}';
      final checksum = CryptoUtils.calculateChecksum(samplePayload);
      expect(checksum, isNotEmpty);
      expect(checksum.length, 64); // SHA-256 hex string length
    });
  });

  group('Multi-Book Scoping Guard Tests', () {
    test('AccountModel can be scoped to active book via copyWith', () {
      const account = AccountModel(
        id: 'acc_1',
        name: 'بانک ملت',
        type: AccountType.bankCard,
        balance: 1000000,
        colorValue: 0xFF3FBC99,
        bookId: 'book_default',
      );

      final scoped = account.copyWith(bookId: 'book_work');
      expect(scoped.bookId, 'book_work');
      expect(scoped.id, 'acc_1');
      expect(scoped.name, 'بانک ملت');
    });
  });

  group('Jalali Date Picker Form Integration Tests', () {
    testWidgets('AppJalaliDatePickerDialog renders Jalali month name and action buttons', (tester) async {
      SharedPreferences.setMockInitialValues({'calendarType': 'jalali', 'appLanguage': 'fa'});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: provider),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fa'),
            home: Scaffold(
              body: AppJalaliDatePickerDialog(
                initialDate: DateTime(2024, 3, 20), // 1 Farvardin 1403
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.textContaining('فروردین'), findsWidgets);
      expect(find.text('تأیید'), findsOneWidget);
      expect(find.text('انصراف'), findsOneWidget);
    });

    testWidgets('LoansScreen start date updates after picking a date in AppJalaliDatePickerDialog', (tester) async {
      SharedPreferences.setMockInitialValues({'calendarType': 'jalali', 'appLanguage': 'fa'});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: provider),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fa'),
            home: const LoansScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap add new loan button in section header
      await tester.tap(find.text('وام جدید'));
      await tester.pumpAndSettle();

      final todayJ = JalaliDate.now();
      final todayFormatted = CurrencyFormatter.toPersianDigits(todayJ.formatShort());
      expect(find.text(todayFormatted), findsOneWidget);

      // Tap start date row
      await tester.tap(find.text(todayFormatted));
      await tester.pumpAndSettle();

      // Pick a different day (e.g. 10 if today != 10, else 15)
      final targetDay = todayJ.day == 10 ? 15 : 10;
      final targetDayPersian = CurrencyFormatter.formatDigits(targetDay, usePersianDigits: true);
      await tester.tap(find.text(targetDayPersian).last);
      await tester.pumpAndSettle();

      // Tap Confirm
      await tester.tap(find.text('تأیید'));
      await tester.pumpAndSettle();

      final expectedJ = JalaliDate(todayJ.year, todayJ.month, targetDay);
      final expectedFormatted = CurrencyFormatter.toPersianDigits(expectedJ.formatShort());
      expect(find.text(expectedFormatted), findsOneWidget);
    });

    testWidgets('AppJalaliDatePickerDialog month arrows navigate prev (left) and next (right) and month/year selection updates selected date', (tester) async {
      SharedPreferences.setMockInitialValues({'calendarType': 'jalali', 'appLanguage': 'fa'});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);
      DateTime? confirmedDate;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: provider),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fa'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () async {
                    confirmedDate = await showAppDatePicker(
                      context: ctx,
                      initialDate: DateTime(2024, 3, 20), // 1 Farvardin 1403
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Verify left chevron is physically on the left of right chevron
      final leftCenter = tester.getCenter(find.byIcon(Icons.chevron_left_rounded));
      final rightCenter = tester.getCenter(find.byIcon(Icons.chevron_right_rounded));
      expect(leftCenter.dx, lessThan(rightCenter.dx));

      // Right chevron -> next month (Ordibehesht)
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      expect(find.textContaining('اردیبهشت'), findsWidgets);

      // Left chevron -> back to Farvardin, then Esfand
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.textContaining('فروردین'), findsWidgets);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.textContaining('اسفند'), findsWidgets);

      // Open year/month selector, pick خرداد, and confirm directly
      await tester.tap(find.byIcon(Icons.arrow_drop_down_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('خرداد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأیید'));
      await tester.pumpAndSettle();

      expect(confirmedDate, isNotNull);
      final pickedJ = JalaliDate.fromDateTime(confirmedDate!);
      expect(pickedJ.month, 3); // Khordad
    });
  });

  group('Phase 1: Bank Cards & Local Backup Tests', () {
    test('AccountModel serializes and deserializes accountNumber and iban cleanly', () {
      const card = AccountModel(
        id: 'acc_card_1',
        name: 'کارت ملت',
        type: AccountType.bankCard,
        balance: 5000000,
        colorValue: 0xFF3B82F6,
        bankName: 'ملت',
        cardNumber: '6104337812345678',
        accountNumber: '1234567890',
        iban: 'IR120120000000123456789012',
      );
      final jsonMap = card.toJson();
      final decoded = AccountModel.fromJson(jsonMap);
      expect(decoded.cardNumber, '6104337812345678');
      expect(decoded.accountNumber, '1234567890');
      expect(decoded.iban, 'IR120120000000123456789012');

      // Backwards compatibility when fields are absent
      final legacy = AccountModel.fromJson({
        'id': 'acc_legacy',
        'name': 'قدیمی',
        'type': 'bankCard',
        'balance': 1000,
      });
      expect(legacy.accountNumber, isNull);
      expect(legacy.iban, isNull);
    });

    test('Backup export and restore preserves bank card accountNumber and iban', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      await provider.addAccount(const AccountModel(
        id: 'acc_bk_1',
        name: 'بلو بانک',
        type: AccountType.bankCard,
        balance: 2500000,
        colorValue: 0xFF0EA5E9,
        bankName: 'بلو',
        cardNumber: '6219861911112222',
        accountNumber: '987654321',
        iban: 'IR990560000000000987654321',
      ));

      final exported = provider.exportBackup();
      final preview = provider.previewBackupContent(exported);
      expect(preview.success, isTrue);
      expect(preview.previewStats?.containsKey('recurringRules'), isTrue);

      await provider.resetAllData();
      expect(provider.accounts.any((a) => a.id == 'acc_bk_1'), isFalse);

      final restored = provider.importBackup(exported);
      expect(restored, isTrue);
      final restoredAcc = provider.accounts.firstWhere((a) => a.id == 'acc_bk_1');
      expect(restoredAcc.cardNumber, '6219861911112222');
      expect(restoredAcc.accountNumber, '987654321');
      expect(restoredAcc.iban, 'IR990560000000000987654321');
    });
  });

  group('Phase 2: Loans UX, Overdue, Custom EndDate & Portfolio Report Tests', () {
    test('LoanModel supports customEndDate override and clearCustomEndDate reset', () {
      final start = DateTime(2026, 3, 21);
      final customEnd = DateTime(2027, 6, 15);
      final loan = LoanModel(
        id: 'loan_custom_1',
        name: 'وام مسکن',
        principal: 100000000,
        totalInstallments: 12,
        installmentAmount: 9500000,
        calculatedImpliedApr: 18.0,
        startDate: start,
        dueDay: 1,
        customEndDate: customEnd,
      );

      expect(loan.endDate, customEnd);
      final roundTrip = LoanModel.fromJson(loan.toJson());
      expect(roundTrip.customEndDate, customEnd);
      expect(roundTrip.endDate, customEnd);

      final reset = roundTrip.copyWith(clearCustomEndDate: true);
      expect(reset.customEndDate, isNull);
      expect(reset.endDate, isNot(customEnd));
    });

    test('LoanModel detects overdue installments and calculates overdueDays', () {
      final start = DateTime(2026, 1, 1);
      final loan = LoanModel(
        id: 'loan_od_1',
        name: 'وام معوق',
        principal: 12000000,
        totalInstallments: 12,
        paidInstallments: 0,
        installmentAmount: 1000000,
        calculatedImpliedApr: 0.0,
        startDate: start,
        dueDay: 5,
      );

      // Gregorian mode: next due date is 2026-01-05
      expect(loan.isOverdueAt(DateTime(2026, 1, 5), false), isFalse);
      expect(loan.isOverdueAt(DateTime(2026, 1, 10), false), isTrue);
      expect(loan.overdueDaysAt(DateTime(2026, 1, 10), false), 5);

      // Jalali mode: 2026-01-01 = 1404/10/11, dueDay=5 -> shifts 1st installment to 1404/11/05 (2026-01-25)
      expect(loan.isOverdueAt(DateTime(2026, 1, 10), true), isFalse);
      expect(loan.isOverdueAt(DateTime(2026, 1, 28), true), isTrue);
      expect(loan.overdueDaysAt(DateTime(2026, 1, 28), true), 3);

      final settled = loan.copyWith(paidInstallments: 12);
      expect(settled.isOverdueAt(DateTime(2026, 12, 31), false), isFalse);
      expect(settled.isOverdueAt(DateTime(2026, 12, 31), true), isFalse);
    });

    test('LoanPortfolioSummary computes total and current-month loan metrics accurately', () {
      final loan1 = LoanModel(
        id: 'l1',
        name: 'وام ۱',
        principal: 10000000,
        totalInstallments: 10,
        paidInstallments: 2,
        installmentAmount: 1200000,
        calculatedImpliedApr: 12,
        startDate: DateTime(2026, 3, 21), // 1405/01/01
        dueDay: 1,
      );
      final loan2 = LoanModel(
        id: 'l2',
        name: 'وام ۲',
        principal: 5000000,
        totalInstallments: 5,
        paidInstallments: 0,
        installmentAmount: 1100000,
        calculatedImpliedApr: 10,
        startDate: DateTime(2026, 3, 21), // 1405/01/01
        dueDay: 1,
      );

      // Reference date in 1405/02/10 (Ordibehesht = 2nd installment, index 1):
      // loan1 has paid 2 (index 0 and 1 -> 1405/02 is PAID), loan2 has paid 0 (index 1 -> UNPAID & OVERDUE)
      final ref = JalaliDate(1405, 2, 10).toDateTime();
      final summary = LoanPortfolioSummary.compute([loan1, loan2], now: ref, isJalali: true);

      expect(summary.totalPaid, 2400000);
      expect(summary.totalRemaining, (8 * 1200000) + (5 * 1100000));
      expect(summary.overdueCount, 1);
      expect(summary.currentMonthDueTotal, 1200000 + 1100000);
      expect(summary.currentMonthPaid, 1200000);
      expect(summary.currentMonthRemaining, 1100000);
    });
  });

  group('Phase 3: Monthly Summary & Drill-Down Breakdown Tests', () {
    test('MonthlyFlowBreakdown splits regular purchases, loan installments, and recurring bills accurately', () {
      final now = DateTime.now();
      final cats = [
        const CategoryModel(id: 'c_food', name: 'خوراک', iconCodePoint: 0xe532, colorValue: 0xFFEF4444, isExpense: true),
        const CategoryModel(id: 'cat_loan', name: 'قسط وام', iconCodePoint: 0xe84f, colorValue: 0xFF8B5CF6, isExpense: true),
        const CategoryModel(id: 'c_bill', name: 'قبض', iconCodePoint: 0xe8b0, colorValue: 0xFFF59E0B, isExpense: true),
      ];
      final txs = [
        TransactionModel(
          id: 't1',
          type: TransactionType.expense,
          amount: 500000,
          accountId: 'a1',
          categoryId: 'c_food',
          date: now,
          jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
        ),
        TransactionModel(
          id: 't2',
          type: TransactionType.expense,
          amount: 2000000,
          accountId: 'a1',
          categoryId: 'cat_loan',
          date: now,
          jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
        ),
        TransactionModel(
          id: 't3',
          type: TransactionType.expense,
          amount: 300000,
          accountId: 'a1',
          categoryId: 'c_bill',
          date: now,
          jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
          isRecurring: true,
        ),
      ];

      final breakdown = MonthlyFlowBreakdown.compute(
        transactions: txs,
        categories: cats,
        isExpense: true,
        isPersian: true,
      );

      expect(breakdown.total, 2800000);
      expect(breakdown.regularTotal, 500000);
      expect(breakdown.loanInstallmentsTotal, 2000000);
      expect(breakdown.recurringTotal, 300000);
      expect(breakdown.categories.first.categoryId, 'cat_loan');
    });
  });

  group('Phase 4: Planned Expenses & Reminders Tests', () {
    test('PlannedExpense respects includeInMonthExpense toggle, completes without double-counting, and survives backup', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      final accId = provider.accounts.first.id;
      final initialBal = provider.accounts.first.balance;
      final now = DateTime.now();

      await provider.addPlannedExpense(PlannedExpenseModel(
        id: 'plan_1',
        title: 'خرید هدفون',
        amount: 400000,
        dueDate: now,
        accountId: accId,
        categoryId: 'cat_other',
        remindMe: true,
        includeInMonthExpense: true,
      ));

      await provider.addPlannedExpense(PlannedExpenseModel(
        id: 'plan_2',
        title: 'خرید اختیاری',
        amount: 250000,
        dueDate: now,
        accountId: accId,
        categoryId: 'cat_other',
        remindMe: true,
        includeInMonthExpense: false,
      ));

      expect(provider.duePlannedExpenses.length, 2);
      expect(provider.currentMonthPlannedExpenseTotal, 400000);
      expect(provider.currentMonthTotalExpenseWithPlanned, provider.currentMonthExpense + 400000);

      // Backup & restore check
      final exported = provider.exportBackup();
      await provider.resetAllData();
      expect(provider.plannedExpenses, isEmpty);
      expect(provider.importBackup(exported), isTrue);
      expect(provider.plannedExpenses.length, 2);

      // Complete plan_1 -> turns into real expense transaction and deducts account balance without double counting
      await provider.completePlannedExpense('plan_1', executedDate: now);
      expect(provider.currentMonthPlannedExpenseTotal, 0);
      expect(provider.currentMonthExpense, 400000);
      expect(provider.currentMonthTotalExpenseWithPlanned, 400000);
      expect(provider.getAccountById(accId)?.balance, initialBal - 400000);
    });
  });

  group('Phase 5: Iranian Card/IBAN, Loan Card Totals, Schedule Label & Icon Library Tests', () {
    test('IranianBankUtils formats and validates 16-digit cards and IR+24-digit Sheba/IBAN', () {
      const cardFmt = IranianCardNumberFormatter();
      final cardRes = cardFmt.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '۶۰۳۷۹۹۷۴۱۲۳۴۵۶۷۸۹۹'),
      );
      expect(cardRes.text, '6037 9974 1234 5678');
      expect(IranianBankUtils.normalizeCardNumber(cardRes.text), '6037997412345678');
      expect(IranianBankUtils.isValidCardNumber('6037997412345678'), isTrue);
      expect(IranianBankUtils.isValidCardNumber('60379974'), isFalse);

      const ibanFmt = IranianIbanFormatter();
      final ibanRes = ibanFmt.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '۱۲۰۱۲۰۰۰۰۰۰۰۱۲۳۴۵۶۷۸۹۰۱۲'),
      );
      expect(ibanRes.text.startsWith('IR12 0120'), isTrue);
      expect(IranianBankUtils.normalizeIban(ibanRes.text), 'IR120120000000123456789012');
      expect(IranianBankUtils.isValidIban('IR120120000000123456789012'), isTrue);
      expect(IranianBankUtils.isValidIban('IR1234'), isFalse);
    });

    test('IconHelper includes all DefaultCategories icons and provides rich searchable library', () {
      expect(IconHelper.library.length, greaterThanOrEqualTo(80));
      for (final def in [...DefaultCategories.expenseCategories, ...DefaultCategories.incomeCategories]) {
        expect(
          IconHelper.availableIcons.containsKey(def.icon.codePoint),
          isTrue,
          reason: 'Missing icon in IconHelper for ${def.id}',
        );
      }
    });

    test('Amortization schedule installment label omits "شماره"', () async {
      final fa = await AppLocalizations.delegate.load(const Locale('fa'));
      expect(fa.installmentNumber, 'قسط');
      expect(fa.installmentNumber.contains('شماره'), isFalse);
    });

    testWidgets('SettingsScreen navigates to BackupAndDataScreen submenu cleanly', (tester) async {
      SharedPreferences.setMockInitialValues({'calendarType': 'jalali', 'appLanguage': 'fa'});
      final storage = await StorageService.init();
      final appProvider = AppProvider(storage);
      final authProvider = AuthProvider(storage);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: appProvider),
            ChangeNotifierProvider.value(value: authProvider),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fa'),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final backupEntry = find.text('پشتیبان‌گیری، بازیابی و خروجی داده‌ها');
      await tester.scrollUntilVisible(backupEntry, 300);
      expect(backupEntry, findsOneWidget);

      await tester.tap(backupEntry);
      await tester.pumpAndSettle();

      expect(find.byType(BackupAndDataScreen), findsOneWidget);
      expect(find.text('پشتیبان‌گیری و داده‌ها'), findsOneWidget);
    });

    test('IranianBankUtils detects all major Iranian banks accurately without prefix conflicts', () {
      // Check uniqueness of prefixes and IBAN codes across registry
      final seenPrefixes = <String>{};
      final seenIbanCodes = <String>{};
      for (final b in IranianBankUtils.banks) {
        for (final p in b.cardPrefixes) {
          expect(seenPrefixes.add(p), isTrue, reason: 'Duplicate card prefix $p');
        }
        for (final c in b.ibanBankCodes) {
          expect(seenIbanCodes.add(c), isTrue, reason: 'Duplicate IBAN code $c');
        }
      }

      expect(IranianBankUtils.detectBankFromCard('6037997412345678')?.id, 'melli');
      expect(IranianBankUtils.detectBankFromCard('6104337812345678')?.id, 'mellat');
      expect(IranianBankUtils.detectBankFromCard('6219861912345678')?.id, 'blu');
      expect(IranianBankUtils.detectBankFromCard('6219861012345678')?.id, 'saman');
      expect(IranianBankUtils.detectBankFromCard('5022291012345678')?.id, 'pasargad');
      expect(IranianBankUtils.detectBankFromCard('6362141012345678')?.id, 'ayandeh');
      expect(IranianBankUtils.detectBankFromCard('6063731012345678')?.id, 'mehr_iran');
      expect(IranianBankUtils.detectBankFromCard('5041721012345678')?.id, 'resalat');

      // IBAN detection
      expect(IranianBankUtils.detectBankFromIban('IR120120000000123456789012')?.id, 'mellat');
      expect(IranianBankUtils.detectBankFromIban('IR880170000000123456789012')?.id, 'melli');

      // Card BIN takes precedence over IBAN (Blu Bank uses Saman Sheba code 056)
      expect(
        IranianBankUtils.detectBank(
          cardNumber: '6219861912345678',
          iban: 'IR990560000000000123456789',
        )?.id,
        'blu',
      );
    });

    testWidgets('NewAccountSheet auto-detects bank name and badge as user types card prefix', (tester) async {
      SharedPreferences.setMockInitialValues({'calendarType': 'jalali', 'appLanguage': 'fa'});
      final storage = await StorageService.init();
      final appProvider = AppProvider(storage);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: appProvider),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fa'),
            home: const Scaffold(body: NewAccountSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter 6-digit Mellat BIN into card field
      final cardField = find.ancestor(
        of: find.byIcon(Icons.credit_card_rounded),
        matching: find.byType(TextField),
      );
      await tester.enterText(cardField, '610433');
      await tester.pumpAndSettle();

      expect(find.text('بانک شناسایی‌شده: بانک ملت'), findsOneWidget);
    });
  });
}


