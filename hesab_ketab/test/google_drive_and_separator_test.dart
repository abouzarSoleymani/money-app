import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/core/utils/currency_formatter.dart';
import 'package:hesab_ketab/core/utils/crypto_utils.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/data/services/google_drive_service.dart';
import 'package:hesab_ketab/providers/app_provider.dart';
import 'package:hesab_ketab/data/models/person_model.dart';
import 'package:hesab_ketab/data/models/asset_model.dart';
import 'package:hesab_ketab/data/models/goal_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThousandsSeparatorInputFormatter Tests', () {
    const formatter = ThousandsSeparatorInputFormatter();

    test('formats English digits with comma separator while typing', () {
      final res1 = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1000', selection: TextSelection.collapsed(offset: 4)),
      );
      expect(res1.text, '1,000');
      expect(res1.selection.end, 5);

      final res2 = formatter.formatEditUpdate(
        res1,
        const TextEditingValue(text: '1,000000', selection: TextSelection.collapsed(offset: 8)),
      );
      expect(res2.text, '1,000,000');
      expect(res2.selection.end, 9);
    });

    test('converts Persian digits and adds separators in real time', () {
      final res = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '۱۲۵۰۰۰۰', selection: TextSelection.collapsed(offset: 7)),
      );
      expect(res.text, '1,250,000');
      expect(res.selection.end, 9);
    });

    test('handles backspace over comma smoothly', () {
      const oldValue = TextEditingValue(text: '1,000', selection: TextSelection.collapsed(offset: 2));
      const newValue = TextEditingValue(text: '1000', selection: TextSelection.collapsed(offset: 1));

      final res = formatter.formatEditUpdate(oldValue, newValue);
      expect(res.text, '0');
    });

    test('CurrencyFormatter.parseAmount parses formatted amounts correctly', () {
      expect(CurrencyFormatter.parseAmount('1,250,000'), 1250000.0);
      expect(CurrencyFormatter.parseAmount('۱,۲۵۰,۰۰۰'), 1250000.0);
      expect(CurrencyFormatter.parseAmount('۵۰,۰۰۰ تومان'), 50000.0);
    });
  });

  group('Google Drive Backup and Restore Engine Tests', () {
    late SharedPreferences prefs;
    late StorageService storageService;
    late GoogleDriveService driveService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      storageService = StorageService(prefs);
      driveService = GoogleDriveService(prefs);
    });

    test('StorageService exports real backup with verifiable SHA-256 checksum', () {
      final exportJson = storageService.exportBackup();
      expect(exportJson.isNotEmpty, true);

      final decoded = json.decode(exportJson) as Map<String, dynamic>;
      expect(decoded['app'], 'HesabKetab');
      expect(decoded['version'], '1.0.0');
      expect(decoded.containsKey('checksum'), true);
      expect(decoded.containsKey('data'), true);

      final expectedChecksum = CryptoUtils.calculateChecksum(decoded['data'] as String);
      expect(decoded['checksum'], expectedChecksum);
    });

    test('StorageService importBackup validates and successfully restores state', () {
      final appData = storageService.loadAppData();
      final accounts = appData['accounts'] as List;
      accounts.add({
        'id': 'test_acc_1',
        'title': 'حساب تست درایو',
        'balance': 7500000.0,
        'type': 'bankCard',
      });
      storageService.saveAppData(appData);

      final exported = storageService.exportBackup();
      expect(exported.contains('حساب تست درایو'), true);

      // Reset storage (returns to default 2 accounts: cash and bank)
      storageService.resetToDefaults();
      final resetData = storageService.loadAppData();
      expect((resetData['accounts'] as List).length, 2);

      // Restore from exported JSON
      final success = storageService.importBackup(exported);
      expect(success, true);

      final restoredData = storageService.loadAppData();
      final restoredAccounts = restoredData['accounts'] as List;
      expect(restoredAccounts.length, 3);
      expect(restoredAccounts.any((a) => a['id'] == 'test_acc_1'), true);
    });

    test('StorageService rejects tampered backup with invalid checksum', () {
      final exported = storageService.exportBackup();
      final decoded = json.decode(exported) as Map<String, dynamic>;
      // Tamper with data without updating checksum
      decoded['data'] = (decoded['data'] as String).replaceAll('book_default', 'book_hacked');

      final tamperedJson = json.encode(decoded);
      final success = storageService.importBackup(tamperedJson);
      expect(success, false);
    });

    test('GoogleDriveService parses and validates backup with rich preview stats', () {
      final sampleBackup = {
        'app': 'HesabKetab',
        'version': '1.0.0',
        'timestamp': DateTime.now().toIso8601String(),
        'checksum': '',
        'data': json.encode({
          'accounts': [
            {'id': 'a1', 'title': 'Acc 1', 'balance': 100.0},
            {'id': 'a2', 'title': 'Acc 2', 'balance': 200.0},
          ],
          'transactions': [
            {'id': 't1', 'amount': 50.0},
            {'id': 't2', 'amount': 60.0},
            {'id': 't3', 'amount': 70.0},
          ],
          'categories': [
            {'id': 'c1', 'name': 'خوراک'},
          ],
          'people': [
            {'id': 'p1', 'name': 'علی'},
          ],
          'loans': [
            {'id': 'l1', 'title': 'وام مسکن'},
          ],
          'goals': [],
          'assets': [],
        }),
      };

      final dataString = sampleBackup['data'] as String;
      sampleBackup['checksum'] = CryptoUtils.calculateChecksum(dataString);
      final jsonPayload = json.encode(sampleBackup);

      final result = driveService.parseAndValidateBackupContent(jsonPayload, fileName: 'test_backup.json');
      expect(result.success, true);
      expect(result.fileName, 'test_backup.json');
      expect(result.previewStats?['accounts'], 2);
      expect(result.previewStats?['transactions'], 3);
      expect(result.previewStats?['categories'], 1);
      expect(result.previewStats?['people'], 1);
      expect(result.previewStats?['loans'], 1);
      expect(result.previewStats?['goals'], 0);
      expect(result.previewStats?['assets'], 0);
    });
  });

  group('People, Assets, and Goals CRUD & Edit Lifecycle Tests', () {
    late StorageService storageService;
    late AppProvider provider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      storageService = StorageService(prefs);
      provider = AppProvider(storageService);
    });

    test('PersonModel create, edit, settle, and delete lifecycle', () async {
      final p = PersonModel(
        id: 'p_test_1',
        name: 'علی رضایی',
        debtBalance: 500000.0,
        avatarColorValue: 0xFF8B5CF6,
        phoneNumber: '09123456789',
        notes: 'قرض اولیه',
        bookId: 'book_default',
      );

      await provider.addPerson(p);
      expect(provider.people.length, 1);
      expect(provider.people.first.name, 'علی رضایی');
      expect(provider.people.first.owesMe, true);

      // Edit Person
      final edited = p.copyWith(name: 'علی رضایی (به‌روز)', debtBalance: -200000.0);
      await provider.updatePerson(edited);
      expect(provider.people.first.name, 'علی رضایی (به‌روز)');
      expect(provider.people.first.iOweThem, true);

      // Settle Person Debt
      await provider.settlePersonDebt(p.id);
      expect(provider.people.first.debtBalance, 0.0);

      // Delete Person
      await provider.deletePerson(p.id);
      expect(provider.people.isEmpty, true);
    });

    test('AssetModel create, edit, and delete lifecycle', () async {
      final a = AssetModel(
        id: 'a_test_1',
        title: 'طلای ۱۸ عیار',
        type: AssetType.goldGram,
        quantity: 10.5,
        unitBuyPrice: 3500000.0,
        unitCurrentPrice: 4200000.0,
        bookId: 'book_default',
      );

      await provider.addAsset(a);
      expect(provider.assets.length, 1);
      expect(provider.assets.first.title, 'طلای ۱۸ عیار');
      expect(provider.assets.first.totalCurrentValue, 10.5 * 4200000.0);

      // Edit Asset
      final updated = a.copyWith(quantity: 12.0, unitCurrentPrice: 4500000.0);
      await provider.updateAsset(updated);
      expect(provider.assets.first.quantity, 12.0);
      expect(provider.assets.first.unitCurrentPrice, 4500000.0);
      expect(provider.assets.first.totalCurrentValue, 12.0 * 4500000.0);

      // Delete Asset
      await provider.deleteAsset(a.id);
      expect(provider.assets.isEmpty, true);
    });

    test('GoalModel create, edit, deposit, and delete lifecycle', () async {
      final g = GoalModel(
        id: 'g_test_1',
        title: 'خرید لپ‌تاپ',
        targetAmount: 50000000.0,
        currentAmount: 10000000.0,
        colorValue: 0xFF10B981,
        iconCodePoint: 0xe84f,
        bookId: 'book_default',
      );

      await provider.addGoal(g);
      expect(provider.goals.length, 1);
      expect(provider.goals.first.progressRatio, 0.2);

      // Edit Goal
      final updated = g.copyWith(title: 'خرید مک‌بوک پرو', targetAmount: 80000000.0);
      await provider.updateGoal(updated);
      expect(provider.goals.first.title, 'خرید مک‌بوک پرو');
      expect(provider.goals.first.targetAmount, 80000000.0);

      // Deposit to Goal
      await provider.depositToGoal(g.id, 30000000.0);
      expect(provider.goals.first.currentAmount, 40000000.0);
      expect(provider.goals.first.progressRatio, 0.5);

      // Delete Goal
      await provider.deleteGoal(g.id);
      expect(provider.goals.isEmpty, true);
    });
  });
}
