import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_model.dart';
import '../models/book_model.dart';
import '../models/account_model.dart';
import '../../core/constants/default_categories.dart';
import '../../core/utils/crypto_utils.dart';

class StorageService {
  static const String _storageKey = 'hesabketab.v1';
  static const String _settingsKey = 'hesabketab.settings.v1';

  final SharedPreferences _prefs;

  SharedPreferences get prefs => _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  /// Load app data for active book
  Map<String, dynamic> loadAppData() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return _generateDefaultData();
    }
    try {
      return json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return _generateDefaultData();
    }
  }

  /// Save app data
  Future<bool> saveAppData(Map<String, dynamic> data) async {
    final raw = json.encode(data);
    return await _prefs.setString(_storageKey, raw);
  }

  /// Load app settings
  Map<String, dynamic> loadSettings() {
    final raw = _prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return {
        'isDarkMode': true,
        'hasCompletedOnboarding': false,
        'isPinEnabled': false,
        'pinHash': '',
        'isBiometricEnabled': false,
        'defaultCurrency': 'IRT',
        'appLanguage': 'fa',
        'calendarType': 'jalali',
        'isLoanNotificationEnabled': true,
        'loanNotificationLeadDays': 3,
        'monthlyBudget': 0.0,
        'budgetRollover': false,
      };
    }
    try {
      return json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {
        'isDarkMode': true,
        'hasCompletedOnboarding': false,
        'isPinEnabled': false,
        'pinHash': '',
        'isBiometricEnabled': false,
        'defaultCurrency': 'IRT',
        'appLanguage': 'fa',
        'calendarType': 'jalali',
        'isLoanNotificationEnabled': true,
        'loanNotificationLeadDays': 3,
        'monthlyBudget': 0.0,
        'budgetRollover': false,
      };
    }
  }

  /// Save settings
  Future<bool> saveSettings(Map<String, dynamic> settings) async {
    final raw = json.encode(settings);
    return await _prefs.setString(_settingsKey, raw);
  }

  /// Generate default initial financial data
  Map<String, dynamic> _generateDefaultData() {
    final defaultBookId = 'book_default';
    final now = DateTime.now();

    List<CategoryModel> categories = [];
    for (var c in DefaultCategories.expenseCategories) {
      categories.add(CategoryModel(
        id: c.id,
        name: c.nameFa,
        iconCodePoint: c.icon.codePoint,
        colorValue: c.color.value,
        parentId: c.parentId,
        isExpense: true,
      ));
    }
    for (var c in DefaultCategories.incomeCategories) {
      categories.add(CategoryModel(
        id: c.id,
        name: c.nameFa,
        iconCodePoint: c.icon.codePoint,
        colorValue: c.color.value,
        parentId: c.parentId,
        isExpense: false,
      ));
    }

    final defaultAccounts = [
      AccountModel(
        id: 'acc_cash',
        name: 'پول نقد',
        type: AccountType.cash,
        balance: 0.0,
        colorValue: 0xFF3FBC99,
        bookId: defaultBookId,
      ),
      AccountModel(
        id: 'acc_bank',
        name: 'حساب بانکی',
        type: AccountType.bankCard,
        balance: 0.0,
        colorValue: 0xFF3B82F6,
        bankName: 'بانک',
        bookId: defaultBookId,
      ),
    ];

    final defaultBooks = [
      BookModel(
        id: defaultBookId,
        name: 'حساب شخصی',
        currency: 'IRT',
        isDefault: true,
        createdAt: now,
      ),
      BookModel(
        id: 'book_business',
        name: 'دفتر کاری',
        currency: 'IRT',
        isDefault: false,
        createdAt: now,
      ),
    ];

    return {
      'activeBookId': defaultBookId,
      'books': defaultBooks.map((e) => e.toJson()).toList(),
      'accounts': defaultAccounts.map((e) => e.toJson()).toList(),
      'categories': categories.map((e) => e.toJson()).toList(),
      'transactions': <Map<String, dynamic>>[],
      'people': <Map<String, dynamic>>[],
      'loans': <Map<String, dynamic>>[],
      'goals': <Map<String, dynamic>>[],
      'assets': <Map<String, dynamic>>[],
      'recurringRules': <Map<String, dynamic>>[],
      'plannedExpenses': <Map<String, dynamic>>[],
    };
  }

  /// Export backup JSON with checksum and settings
  String exportBackup() {
    final rawData = _prefs.getString(_storageKey) ?? json.encode(_generateDefaultData());
    final rawSettings = _prefs.getString(_settingsKey);
    final checksum = CryptoUtils.calculateChecksum(rawData);
    final payload = {
      'app': 'HesabKetab',
      'version': '1.0.0',
      'timestamp': DateTime.now().toIso8601String(),
      'checksum': checksum,
      'data': rawData,
      'settings': rawSettings,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Import backup JSON with checksum verification and format flexibility
  bool importBackup(String backupJson) {
    try {
      final decoded = json.decode(backupJson);
      if (decoded is! Map<String, dynamic>) {
        return false;
      }

      String rawData;
      String? expectedChecksum;

      if (decoded.containsKey('data')) {
        final dataField = decoded['data'];
        if (dataField is String) {
          rawData = dataField;
        } else if (dataField is Map) {
          rawData = json.encode(dataField);
        } else {
          return false;
        }
        expectedChecksum = decoded['checksum'] as String?;

        // Handle legacy double-wrapped payloads gracefully
        try {
          final maybeInner = json.decode(rawData);
          if (maybeInner is Map<String, dynamic> &&
              maybeInner.containsKey('data') &&
              !maybeInner.containsKey('accounts') &&
              !maybeInner.containsKey('transactions')) {
            if (expectedChecksum != null && expectedChecksum.isNotEmpty) {
              if (expectedChecksum != CryptoUtils.calculateChecksum(rawData)) {
                return false;
              }
            }
            final innerData = maybeInner['data'];
            rawData = innerData is String ? innerData : json.encode(innerData);
            expectedChecksum = maybeInner['checksum'] as String?;
            if (!decoded.containsKey('settings') && maybeInner['settings'] != null) {
              decoded['settings'] = maybeInner['settings'];
            }
          }
        } catch (_) {}
      } else if (decoded.containsKey('accounts') || decoded.containsKey('transactions')) {
        // Direct unencapsulated app data
        rawData = json.encode(decoded);
      } else {
        return false;
      }

      // Check integrity if checksum was provided
      if (expectedChecksum != null && expectedChecksum.isNotEmpty) {
        final calculatedChecksum = CryptoUtils.calculateChecksum(rawData);
        if (expectedChecksum != calculatedChecksum) {
          return false; // Tampered or corrupted backup
        }
      }

      // Validate that rawData is a valid JSON object before overwriting live storage
      final parsedData = json.decode(rawData);
      if (parsedData is! Map<String, dynamic>) {
        return false;
      }

      // Restore data
      _prefs.setString(_storageKey, rawData);

      // Restore settings if present
      if (decoded.containsKey('settings') && decoded['settings'] != null) {
        final settingsVal = decoded['settings'];
        if (settingsVal is String && settingsVal.isNotEmpty) {
          _prefs.setString(_settingsKey, settingsVal);
        } else if (settingsVal is Map) {
          _prefs.setString(_settingsKey, json.encode(settingsVal));
        }
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reset all local data to factory defaults
  Future<bool> resetToDefaults() async {
    final defaultData = json.encode(_generateDefaultData());
    return await _prefs.setString(_storageKey, defaultData);
  }
}
