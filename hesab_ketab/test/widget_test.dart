import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/core/utils/jalali_engine.dart';
import 'package:hesab_ketab/core/utils/currency_formatter.dart';
import 'package:hesab_ketab/core/utils/financial_math.dart';
import 'package:hesab_ketab/core/utils/crypto_utils.dart';
import 'package:hesab_ketab/data/services/google_drive_service.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/data/models/loan_model.dart';
import 'package:hesab_ketab/data/models/account_model.dart';
import 'package:hesab_ketab/l10n/app_localizations.dart';
import 'package:hesab_ketab/providers/app_provider.dart';
import 'package:hesab_ketab/presentation/widgets/app_date_picker_dialog.dart';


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
  });
}


