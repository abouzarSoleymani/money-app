import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/core/utils/export_utils.dart';
import 'package:hesab_ketab/core/utils/financial_math.dart';
import 'package:hesab_ketab/core/utils/icon_helper.dart';
import 'package:hesab_ketab/core/utils/iranian_bank_utils.dart';
import 'package:hesab_ketab/core/utils/jalali_engine.dart';
import 'package:hesab_ketab/data/models/account_model.dart';
import 'package:hesab_ketab/data/models/asset_model.dart';
import 'package:hesab_ketab/data/models/category_model.dart';
import 'package:hesab_ketab/data/models/goal_model.dart';
import 'package:hesab_ketab/data/models/loan_model.dart';
import 'package:hesab_ketab/data/models/person_model.dart';
import 'package:hesab_ketab/data/models/planned_expense_model.dart';
import 'package:hesab_ketab/data/models/recurring_rule_model.dart';
import 'package:hesab_ketab/data/models/transaction_model.dart';
import 'package:hesab_ketab/data/services/local_backup_service.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/presentation/widgets/monthly_breakdown_sheet.dart';
import 'package:hesab_ketab/providers/app_provider.dart';
import 'package:hesab_ketab/providers/auth_provider.dart';

void main() {
  group('Full App End-to-End Scenarios (All Modules)', () {
    test('1. Auth & PIN lock lifecycle: set, lock, reject wrong PIN, unlock, biometrics, remove', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final auth = AuthProvider(storage);

      expect(auth.isPinEnabled, isFalse);
      await auth.setPin('4826');
      expect(auth.isPinEnabled, isTrue);

      auth.lockApp();
      expect(auth.isLocked, isTrue);
      for (final d in ['0', '0', '0', '0']) {
        auth.appendPinDigit(d);
      }
      expect(auth.verifyAndUnlock(), isFalse);
      expect(auth.isLocked, isTrue);

      for (final d in ['4', '8', '2', '6']) {
        auth.appendPinDigit(d);
      }
      expect(auth.verifyAndUnlock(), isTrue);
      expect(auth.isLocked, isFalse);

      await auth.toggleBiometrics(true);
      expect(auth.isBiometricEnabled, isTrue);

      await auth.removePin();
      expect(auth.isPinEnabled, isFalse);
    });

    test('2. Multi-book isolation, accounts, multi-currency, transactions & reversal on delete', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      await provider.addAccount(const AccountModel(
        id: 'acc_melli',
        name: 'ملی',
        type: AccountType.bankCard,
        balance: 10000000,
        colorValue: 0xFF1E3A8A,
        bankName: 'بانک ملی ایران',
        cardNumber: '6037997412345678',
        accountNumber: '0101234567',
        iban: 'IR880170000000010123456789',
      ));
      await provider.setExchangeRate('USD', 70000);
      await provider.addAccount(const AccountModel(
        id: 'acc_usd',
        name: 'دلار',
        type: AccountType.cash,
        balance: 100,
        currency: 'USD',
        colorValue: 0xFF10B981,
      ));
      await provider.addAccount(const AccountModel(
        id: 'acc_hidden',
        name: 'پس‌انداز مخفی',
        type: AccountType.savings,
        balance: 5000000,
        colorValue: 0xFF64748B,
        includeInTotal: false,
      ));

      // 10,000,000 + (100 * 70,000) = 17,000,000 (acc_hidden excluded)
      expect(provider.totalLiquidBalance, 17000000);

      final now = DateTime.now();
      final jNow = JalaliDate.fromDateTime(now).formatShort();

      await provider.addTransaction(TransactionModel(
        id: 'tx_inc',
        type: TransactionType.income,
        amount: 2000000,
        accountId: 'acc_melli',
        categoryId: 'cat_salary',
        date: now,
        jalaliDate: jNow,
      ));
      await provider.addTransaction(TransactionModel(
        id: 'tx_exp',
        type: TransactionType.expense,
        amount: 500000,
        accountId: 'acc_melli',
        categoryId: 'cat_food',
        date: now,
        jalaliDate: jNow,
      ));
      await provider.addTransaction(TransactionModel(
        id: 'tx_tr',
        type: TransactionType.transfer,
        amount: 1000000,
        accountId: 'acc_melli',
        targetAccountId: 'acc_cash',
        categoryId: 'cat_transfer',
        date: now,
        jalaliDate: jNow,
      ));

      expect(provider.getAccountById('acc_melli')?.balance, 10500000);
      expect(provider.getAccountById('acc_cash')?.balance, 1000000);
      expect(provider.currentMonthIncome, 2000000);
      expect(provider.currentMonthExpense, 500000);

      // Deleting transfer reverses both source and destination balances
      await provider.deleteTransaction('tx_tr');
      expect(provider.getAccountById('acc_melli')?.balance, 11500000);
      expect(provider.getAccountById('acc_cash')?.balance, 0);

      // Add and switch to a new book -> verify complete isolation
      await provider.addBook('کاری');
      final workBook = provider.books.firstWhere((b) => b.name == 'کاری');
      provider.switchBook(workBook.id);
      expect(provider.activeBookId, workBook.id);
      expect(provider.transactions, isEmpty);
      expect(provider.accounts.where((a) => a.id == 'acc_melli'), isEmpty);

      // Switch back -> default book data intact
      provider.switchBook('book_default');
      expect(provider.transactions.length, 2);
    });

    test('3. Categories, monthly budget, people debts, goals, assets, loans & debt simulator', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      await provider.addCategory(CategoryModel(
        id: 'cat_custom_coffee',
        name: 'قهوه',
        iconCodePoint: IconHelper.library.first.codePoint,
        colorValue: 0xFF3FBC99,
        isExpense: true,
        budgetLimit: 1000000,
      ));
      expect(provider.categories.any((c) => c.id == 'cat_custom_coffee'), isTrue);

      provider.setMonthlyBudget(10000000);
      expect(provider.monthlyBudget, 10000000);
      expect(provider.currentMonthBudgetRemaining, 10000000);

      await provider.addPerson(const PersonModel(
        id: 'p_ali',
        name: 'علی',
        debtBalance: 2000000,
        avatarColorValue: 0xFF3FBC99,
      ));
      expect(provider.people.first.owesMe, isTrue);
      await provider.settlePersonDebt('p_ali');
      expect(provider.people.first.isSettled, isTrue);

      await provider.addGoal(GoalModel(
        id: 'g_laptop',
        title: 'لپ‌تاپ',
        targetAmount: 50000000,
        currentAmount: 0,
        colorValue: 0xFF3FBC99,
        iconCodePoint: IconHelper.library.first.codePoint,
      ));
      await provider.depositToGoal('g_laptop', 10000000);
      expect(provider.goals.first.currentAmount, 10000000);

      await provider.addAsset(const AssetModel(
        id: 'ast_gold',
        title: 'سکه امامی',
        type: AssetType.goldCoinEmami,
        quantity: 2,
        unitBuyPrice: 40000000,
        unitCurrentPrice: 50000000,
      ));
      expect(provider.totalAssetsValue, 100000000);

      await provider.addAccount(const AccountModel(
        id: 'acc_loan_pay',
        name: 'حساب قسط',
        type: AccountType.bankCard,
        balance: 5000000,
        colorValue: 0xFF991B1B,
        cardNumber: '6104337812345678',
      ));
      final loan = LoanModel(
        id: 'loan_1',
        name: 'وام ضروری',
        principal: 10000000,
        totalInstallments: 10,
        installmentAmount: 1100000,
        calculatedImpliedApr: 21.5,
        startDate: DateTime(2026, 3, 21),
        dueDay: 1,
        accountId: 'acc_loan_pay',
      );
      await provider.addLoan(loan);
      await provider.payLoanInstallment('loan_1');
      expect(provider.loans.first.paidInstallments, 1);
      expect(provider.getAccountById('acc_loan_pay')?.balance, 3900000);

      final sim = FinancialMath.simulateDebtPayoff(
        debts: const [
          DebtItem(id: 'd1', name: 'A', balance: 5000000, apr: 18, minPayment: 500000),
          DebtItem(id: 'd2', name: 'B', balance: 10000000, apr: 24, minPayment: 1000000),
        ],
        extraMonthlyBudget: 1000000,
        strategy: DebtStrategy.avalanche,
      );
      expect(sim.totalMonths, greaterThan(0));
      expect(sim.monthlyHistory.length, sim.totalMonths);
    });

    test('4. Breakdown, Recurring, Planned, CSV, PDF, .rkz Encrypted & Local Backup round-trip', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();
      final provider = AppProvider(storage);

      final now = DateTime.now();
      final jNow = JalaliDate.fromDateTime(now).formatShort();
      final accId = provider.accounts.first.id;

      await provider.addTransaction(TransactionModel(
        id: 'tx_r1',
        type: TransactionType.expense,
        amount: 350000,
        accountId: accId,
        categoryId: 'cat_food',
        date: now,
        jalaliDate: jNow,
      ));
      await provider.addTransaction(TransactionModel(
        id: 'tx_r2',
        type: TransactionType.expense,
        amount: 1200000,
        accountId: accId,
        categoryId: 'cat_loan',
        date: now,
        jalaliDate: jNow,
      ));
      await provider.addRecurringRule(RecurringRuleModel(
        id: 'rec_net',
        title: 'اینترنت',
        amount: 200000,
        type: TransactionType.expense,
        frequency: RecurrenceFrequency.monthly,
        dayOfMonth: 1,
        accountId: accId,
        categoryId: 'cat_bills',
        lastTriggerDate: now.subtract(const Duration(days: 35)),
      ));
      await provider.processDueRecurringRules(now: now);

      await provider.addPlannedExpense(PlannedExpenseModel(
        id: 'plan_gift',
        title: 'هدیه',
        amount: 450000,
        dueDate: now,
        accountId: accId,
        categoryId: 'cat_gift',
        remindMe: true,
        includeInMonthExpense: true,
      ));

      final breakdown = MonthlyFlowBreakdown.compute(
        transactions: provider.currentMonthTransactions,
        categories: provider.categories,
        isExpense: true,
        isPersian: true,
      );
      expect(breakdown.regularTotal, 350000);
      expect(breakdown.loanInstallmentsTotal, 1200000);

      final csv = ExportUtils.generateTransactionsCsv(
        transactions: provider.transactions,
        accounts: provider.accounts,
        categories: provider.categories,
        isJalali: true,
        isPersian: true,
      );
      expect(csv.contains('350000'), isTrue);

      final pdfBytes = ExportUtils.generateSummaryPdf(
        title: 'HesabKetab',
        periodLabel: '1405',
        totalIncome: 0,
        totalExpense: 1550000,
        netSavings: -1550000,
        savingsRate: 0,
        currencyCode: 'IRT',
        topCategories: const [MapEntry('Loan', 1200000)],
      );
      expect(String.fromCharCodes(pdfBytes.take(8)), startsWith('%PDF-1.4'));

      final plainJson = provider.exportBackup();
      final rkz = ExportUtils.encryptBackupRkz(plainJson, 'StrongPass99');
      expect(ExportUtils.decryptBackupRkz(rkz, 'WrongPass'), isNull);
      final decrypted = ExportUtils.decryptBackupRkz(rkz, 'StrongPass99');
      expect(decrypted, isNotNull);

      final tempDir = await Directory.systemTemp.createTemp('hk_e2e_');
      try {
        final localBackup = LocalBackupService(baseDirProvider: () async => tempDir);
        final savedInfo = await localBackup.saveBackupToLocalArchive(decrypted!);
        final list = await localBackup.listLocalBackups();
        expect(list.length, 1);
        expect(list.first.fileName, savedInfo.fileName);

        await provider.resetAllData();
        expect(provider.transactions, isEmpty);
        expect(provider.plannedExpenses, isEmpty);

        final fileContent = await File(savedInfo.filePath).readAsString();
        expect(provider.importBackup(fileContent), isTrue);
        expect(provider.transactions.length, greaterThanOrEqualTo(2));
        expect(provider.plannedExpenses.length, 1);
        expect(IranianBankUtils.detectBankFromCard('6037991234567890')?.id, 'melli');
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}
