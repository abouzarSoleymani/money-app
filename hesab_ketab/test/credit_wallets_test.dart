import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/data/models/account_model.dart';
import 'package:hesab_ketab/data/models/credit_wallet_model.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/providers/app_provider.dart';

void main() {
  group('Credit Wallets (BNPL: SnappPay / DigiPay / TorobPay / Tapsi)', () {
    late StorageService storage;
    late AppProvider provider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = await StorageService.init();
      provider = AppProvider(storage);

      await provider.addAccount(AccountModel(
        id: 'bank_1',
        name: 'کارت ملت',
        type: AccountType.bankCard,
        balance: 10000000,
        colorValue: Colors.blue.value,
        bookId: provider.activeBookId,
      ));
    });

    test('SnappPay 4-part purchase deducts 1st installment from bank, adds 3/4 to usedCredit, and updates netWorth without inflating liquid balance', () async {
      final snapp = CreditWalletModel(
        id: 'cw_snapp',
        name: 'اسنپ‌پی',
        brand: CreditProviderBrand.snappPay,
        creditLimit: 10000000,
        bookId: provider.activeBookId,
      );
      await provider.addCreditWallet(snapp);

      // Liquid balance must NOT include creditLimit
      expect(provider.totalLiquidBalance, 10000000);
      expect(provider.totalAvailableCredit, 10000000);

      // Record 4,000,000 4-part BNPL purchase with 1st installment paid from bank_1
      await provider.recordCreditPurchase(
        walletId: snapp.id,
        title: 'خرید گوشی',
        totalAmount: 4000000,
        installmentsCount: 4,
        categoryId: 'cat_shopping',
        firstInstallmentBankAccountId: 'bank_1',
      );

      // Bank balance: 10M - 1M = 9M
      expect(provider.totalLiquidBalance, 9000000);
      // Credit used: 3M (3 remaining installments), available: 7M
      expect(provider.totalCreditUsed, 3000000);
      expect(provider.totalAvailableCredit, 7000000);
      // Net worth: 9M liquid - 3M credit debt = 6M (reflecting full 4M purchase)
      expect(provider.netWorth, 6000000);
      // Monthly expense shows full 4M purchase
      expect(provider.currentMonthExpense, 4000000);
      // Plan created with 1 of 4 paid
      expect(provider.creditPlans.length, 1);
      expect(provider.creditPlans.first.paidInstallments, 1);
      expect(provider.creditPlans.first.remainingInstallments, 3);
    });

    test('Settling credit installment frees available credit and avoids double-counting expenses', () async {
      final digi = CreditWalletModel(
        id: 'cw_digi',
        name: 'دیجی‌پی',
        brand: CreditProviderBrand.digiPay,
        creditLimit: 8000000,
        bookId: provider.activeBookId,
      );
      await provider.addCreditWallet(digi);

      await provider.recordCreditPurchase(
        walletId: digi.id,
        title: 'لوازم خانگی',
        totalAmount: 4000000,
        installmentsCount: 4,
        categoryId: 'cat_shopping',
        firstInstallmentBankAccountId: 'bank_1',
      );

      final plan = provider.creditPlans.first;
      // Pay 2nd installment (1,000,000) from bank_1
      await provider.settleCreditInstallment(
        walletId: digi.id,
        planId: plan.id,
        amount: plan.installmentAmount,
        fromBankAccountId: 'bank_1',
      );

      // Bank: 9M - 1M = 8M; Credit used: 3M - 1M = 2M; Free credit: 6M
      expect(provider.totalLiquidBalance, 8000000);
      expect(provider.totalCreditUsed, 2000000);
      expect(provider.totalAvailableCredit, 6000000);
      // Net worth remains 8M - 2M = 6M
      expect(provider.netWorth, 6000000);
      // Expense is STILL 4M (settlement is a transfer, NOT double-counted as expense!)
      expect(provider.currentMonthExpense, 4000000);
      expect(provider.creditPlans.first.paidInstallments, 2);
    });

    test('Tapsi single-statement monthly credit + full statement settlement persists across reload', () async {
      final tapsi = CreditWalletModel(
        id: 'cw_tapsi',
        name: 'تپسی',
        brand: CreditProviderBrand.tapsi,
        creditLimit: 3000000,
        bookId: provider.activeBookId,
      );
      await provider.addCreditWallet(tapsi);

      await provider.recordCreditPurchase(
        walletId: tapsi.id,
        title: 'کرایه سفرها',
        totalAmount: 500000,
        installmentsCount: 1,
        categoryId: 'cat_transport',
      );

      expect(provider.totalLiquidBalance, 10000000);
      expect(provider.totalCreditUsed, 500000);
      expect(provider.netWorth, 9500000);

      await provider.settleFullWalletStatement(
        walletId: tapsi.id,
        fromBankAccountId: 'bank_1',
      );

      expect(provider.totalLiquidBalance, 9500000);
      expect(provider.totalCreditUsed, 0);
      expect(provider.totalAvailableCredit, 3000000);
      expect(provider.creditPlans.first.isFullyPaid, isTrue);

      // Verify persistence across AppProvider reload
      final reloaded = AppProvider(storage);
      expect(reloaded.creditWallets.length, 1);
      expect(reloaded.creditWallets.first.brand, CreditProviderBrand.tapsi);
      expect(reloaded.creditWallets.first.usedCredit, 0);
      expect(reloaded.creditPlans.first.isFullyPaid, isTrue);
    });

    test('Interactive schedule toggling (mark paid & unmark) adjusts usedCredit and remaining installments cleanly', () async {
      final snapp = CreditWalletModel(
        id: 'cw_snapp_sched',
        name: 'اسنپ‌پی',
        brand: CreditProviderBrand.snappPay,
        creditLimit: 8000000,
        bookId: provider.activeBookId,
      );
      await provider.addCreditWallet(snapp);

      await provider.recordCreditPurchase(
        walletId: snapp.id,
        title: 'سفارش قسطی',
        totalAmount: 4000000,
        installmentsCount: 4,
        categoryId: 'cat_shopping',
        firstInstallmentBankAccountId: 'bank_1',
      );

      final planId = provider.creditPlans.first.id;
      expect(provider.creditPlans.first.paidInstallments, 1);
      expect(provider.totalCreditUsed, 3000000);

      // Toggle installment 3 paid -> 3 of 4 paid, usedCredit = 1,000,000
      await provider.setCreditPlanPaidInstallments(planId, 3);
      expect(provider.creditPlans.first.paidInstallments, 3);
      expect(provider.creditPlans.first.remainingInstallments, 1);
      expect(provider.totalCreditUsed, 1000000);

      // Unmark back to 2 -> 2 of 4 paid, usedCredit = 2,000,000
      await provider.setCreditPlanPaidInstallments(planId, 2);
      expect(provider.creditPlans.first.paidInstallments, 2);
      expect(provider.creditPlans.first.remainingInstallments, 2);
      expect(provider.totalCreditUsed, 2000000);
    });
  });
}

