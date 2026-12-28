import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/data/models/account_model.dart';
import 'package:hesab_ketab/data/models/commitment_model.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/providers/app_provider.dart';

void main() {
  group('Commitments & Family Fund (اقساط و تعهدات)', () {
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
        balance: 20000000,
        colorValue: Colors.blue.value,
        bookId: provider.activeBookId,
      ));
    });

    test('Car insurance with upfront payment, custom bank payment, and schedule toggle updates balances and netWorth', () async {
      final schedule = CommitmentModel.generateSchedule(
        startDate: DateTime(2026, 4, 1),
        count: 4,
        installmentAmount: 2000000,
        frequency: PaymentFrequency.monthly,
      );

      final insurance = CommitmentModel(
        id: 'com_ins_1',
        bookId: provider.activeBookId,
        title: 'بیمه شخص ثالث پژو',
        type: CommitmentType.insuranceService,
        counterparty: 'بیمه ایران',
        defaultAccountId: 'bank_1',
        startDate: DateTime(2026, 4, 1),
        upfrontPayment: 3000000,
        installments: schedule,
      );

      await provider.addCommitment(insurance, deductUpfrontFromAccount: true);

      // Bank balance: 20M - 3M upfront = 17M; remaining debt: 8M -> NetWorth = 9M
      expect(provider.totalLiquidBalance, 17000000);
      expect(provider.totalCommitmentsDebt, 8000000);
      expect(provider.netWorth, 9000000);

      // Pay installment 1 with custom amount 2,500,000 from bank_1
      await provider.payCommitmentInstallment(
        commitmentId: insurance.id,
        installmentIndex: 1,
        customAmount: 2500000,
        fromAccountId: 'bank_1',
      );

      // Bank: 17M - 2.5M = 14.5M; remaining installments (2,3,4) = 6M -> NetWorth = 8.5M
      expect(provider.totalLiquidBalance, 14500000);
      expect(provider.totalCommitmentsDebt, 6000000);
      expect(provider.netWorth, 8500000);

      // Toggle installment 2 paid & unmark it
      await provider.toggleCommitmentInstallment(insurance.id, 2);
      expect(provider.commitments.first.paidInstallmentsCount, 2);
      expect(provider.totalCommitmentsDebt, 4000000);

      await provider.toggleCommitmentInstallment(insurance.id, 2);
      expect(provider.commitments.first.paidInstallmentsCount, 1);
      expect(provider.totalCommitmentsDebt, 6000000);
    });

    test('Family fund (ROSCA) acts as asset before winning and flips to debt after winning payout, persisting across reload', () async {
      final schedule = CommitmentModel.generateSchedule(
        startDate: DateTime(2026, 4, 1),
        count: 10,
        installmentAmount: 2000000,
        frequency: PaymentFrequency.monthly,
      );

      final fund = CommitmentModel(
        id: 'com_fund_1',
        bookId: provider.activeBookId,
        title: 'صندوق فامیلی ۲۰ میلیونی',
        type: CommitmentType.familyFund,
        totalPotAmount: 20000000,
        defaultAccountId: 'bank_1',
        startDate: DateTime(2026, 4, 1),
        installments: schedule,
      );

      await provider.addCommitment(fund);

      // Pay 2 installments from bank_1 (4M total) BEFORE winning
      await provider.payCommitmentInstallment(
        commitmentId: fund.id,
        installmentIndex: 1,
        customAmount: 2000000,
        fromAccountId: 'bank_1',
      );
      await provider.payCommitmentInstallment(
        commitmentId: fund.id,
        installmentIndex: 2,
        customAmount: 2000000,
        fromAccountId: 'bank_1',
      );

      // Bank: 16M, Fund Asset: 4M, Debt: 0 -> NetWorth stays 20M!
      expect(provider.totalLiquidBalance, 16000000);
      expect(provider.totalCommitmentsAsset, 4000000);
      expect(provider.totalCommitmentsDebt, 0);
      expect(provider.netWorth, 20000000);

      // Win the 20M pot -> credited to bank_1, remaining 8 installments (16M) become debt!
      await provider.markFamilyFundWon(
        commitmentId: fund.id,
        toAccountId: 'bank_1',
        potAmount: 20000000,
      );

      expect(provider.totalLiquidBalance, 36000000);
      expect(provider.totalCommitmentsAsset, 0);
      expect(provider.totalCommitmentsDebt, 16000000);
      expect(provider.netWorth, 20000000);

      // Verify persistence on reload
      final reloaded = AppProvider(storage);
      expect(reloaded.commitments.length, 1);
      expect(reloaded.commitments.first.hasWon, isTrue);
      expect(reloaded.totalCommitmentsDebt, 16000000);
    });
  });
}

