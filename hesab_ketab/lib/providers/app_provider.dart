import 'package:flutter/material.dart';
import '../data/models/account_model.dart';
import '../data/models/transaction_model.dart';
import '../data/models/category_model.dart';
import '../data/models/person_model.dart';
import '../data/models/loan_model.dart';
import '../data/models/goal_model.dart';
import '../data/models/asset_model.dart';
import '../data/models/recurring_rule_model.dart';
import '../data/models/planned_expense_model.dart';
import '../data/models/credit_wallet_model.dart';
import '../data/models/commitment_model.dart';
import '../data/models/book_model.dart';
import '../data/services/storage_service.dart';
import '../data/services/google_drive_service.dart';
import '../data/services/local_backup_service.dart';
import '../data/services/notification_service.dart';
import '../core/utils/financial_math.dart';
import '../core/utils/jalali_engine.dart';

class AppProvider extends ChangeNotifier {
  final StorageService _storageService;
  late final GoogleDriveService _googleDriveService;
  late final LocalBackupService _localBackupService;

  bool _isDarkMode = true;
  bool _hasCompletedOnboarding = true;
  String _activeBookId = 'book_default';
  String _currency = 'IRT';
  bool _isBalanceHidden = false;

  // Multi-language, calendar & notifications
  String _appLanguage = 'fa';
  String _calendarType = 'jalali';
  bool _isLoanNotificationEnabled = true;
  int _loanNotificationLeadDays = 3;

  // Monthly Budget & Rollover
  double _monthlyBudget = 0.0;
  bool _budgetRollover = false;

  // Multi-currency exchange rates relative to base currency (code -> multiplier to base)
  static const Map<String, double> _defaultRatesToIrt = {
    'IRT': 1.0,
    'IRR': 0.1,
    'USD': 60000.0,
    'EUR': 65000.0,
    'GBP': 76000.0,
    'AED': 16300.0,
    'TRY': 1750.0,
    'CAD': 44000.0,
    'AUD': 39000.0,
    'USDT': 60000.0,
  };
  Map<String, double> _exchangeRates = Map<String, double>.from(_defaultRatesToIrt);

  List<BookModel> _books = [];
  List<AccountModel> _accounts = [];
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  List<PersonModel> _people = [];
  List<LoanModel> _loans = [];
  List<GoalModel> _goals = [];
  List<AssetModel> _assets = [];
  List<RecurringRuleModel> _recurringRules = [];
  List<PlannedExpenseModel> _plannedExpenses = [];
  List<CreditWalletModel> _creditWallets = [];
  List<CreditPurchasePlan> _creditPlans = [];
  List<CommitmentModel> _commitments = [];

  // Filter state for transactions
  String _searchQuery = '';
  String? _selectedCategoryFilter;
  TransactionType? _selectedTypeFilter;
  JalaliDate _selectedCalendarMonth = JalaliDate.now();

  AppProvider(
    this._storageService, [
    GoogleDriveService? googleDriveService,
    LocalBackupService? localBackupService,
  ]) {
    _googleDriveService = googleDriveService ?? GoogleDriveService(_storageService.prefs);
    _localBackupService = localBackupService ?? LocalBackupService();
    _loadState();
    checkAndRunScheduledGoogleDriveBackup();
  }

  // Getters
  bool get isDarkMode => _isDarkMode;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String get activeBookId => _activeBookId;
  String get currency => _currency;
  String get currencyName => _currency == 'IRT' ? (isPersian ? 'تومان' : 'Toman') : _currency;
  bool get isBalanceHidden => _isBalanceHidden;

  String get appLanguage => _appLanguage;
  bool get isPersian => _appLanguage == 'fa';
  bool get isRtl => _appLanguage == 'fa';
  String get calendarType => _calendarType;
  bool get isJalaliCalendar => _calendarType == 'jalali';
  bool get isLoanNotificationEnabled => _isLoanNotificationEnabled;
  int get loanNotificationLeadDays => _loanNotificationLeadDays;

  double get monthlyBudget => _monthlyBudget;
  bool get budgetRollover => _budgetRollover;
  double get currentMonthBudgetRemaining => (_monthlyBudget > 0) ? (_monthlyBudget - currentMonthExpense) : 0.0;
  double get currentMonthBudgetProgress => (_monthlyBudget > 0) ? (currentMonthExpense / _monthlyBudget) : 0.0;

  List<BookModel> get books => List.unmodifiable(_books);
  List<AccountModel> get accounts => List.unmodifiable(_accounts.where((a) => a.bookId == _activeBookId || (a.bookId.isEmpty && _activeBookId == 'book_default')).toList());
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<TransactionModel> get transactions => List.unmodifiable(_transactions.where((t) => t.bookId == _activeBookId || (t.bookId.isEmpty && _activeBookId == 'book_default')).toList());
  List<PersonModel> get people => List.unmodifiable(_people.where((p) => p.bookId == _activeBookId || (p.bookId.isEmpty && _activeBookId == 'book_default')).toList());
  List<LoanModel> get loans => List.unmodifiable(_loans.where((l) => l.bookId == _activeBookId || (l.bookId.isEmpty && _activeBookId == 'book_default')).toList());
  List<GoalModel> get goals => List.unmodifiable(_goals.where((g) => g.bookId == _activeBookId || (g.bookId.isEmpty && _activeBookId == 'book_default')).toList());
  List<AssetModel> get assets => List.unmodifiable(_assets.where((a) => a.bookId == _activeBookId || (a.bookId.isEmpty && _activeBookId == 'book_default')).toList());
  List<RecurringRuleModel> get recurringRules => List.unmodifiable(
        _recurringRules.where((r) => r.bookId == _activeBookId),
      );
  List<PlannedExpenseModel> get plannedExpenses => List.unmodifiable(
        _plannedExpenses
            .where((p) => p.bookId == _activeBookId || (p.bookId.isEmpty && _activeBookId == 'book_default'))
            .toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate)),
      );
  List<PlannedExpenseModel> get duePlannedExpenses => plannedExpenses
      .where((p) => p.isDueForReminder())
      .toList();
  List<CreditWalletModel> get creditWallets => List.unmodifiable(
        _creditWallets.where((w) => w.bookId == _activeBookId || (w.bookId.isEmpty && _activeBookId == 'book_default')).toList(),
      );
  List<CreditPurchasePlan> get creditPlans => List.unmodifiable(
        _creditPlans
            .where((p) => p.bookId == _activeBookId || (p.bookId.isEmpty && _activeBookId == 'book_default'))
            .toList()
          ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate)),
      );
  double get totalCreditUsed => creditWallets.fold(0.0, (acc, w) => acc + w.usedCredit);
  double get totalCreditLimit => creditWallets.fold(0.0, (acc, w) => acc + w.creditLimit);
  double get totalAvailableCredit => creditWallets.fold(0.0, (acc, w) => acc + w.availableCredit);
  List<CommitmentModel> get commitments => List.unmodifiable(
        _commitments
            .where((c) => c.bookId == _activeBookId || (c.bookId.isEmpty && _activeBookId == 'book_default'))
            .toList(),
      );
  double get totalCommitmentsAsset =>
      commitments.fold(0.0, (acc, c) => acc + c.netWorthAssetContribution);
  double get totalCommitmentsDebt =>
      commitments.fold(0.0, (acc, c) => acc + c.netWorthDebtContribution);
  double get currentMonthPlannedExpenseTotal {
    final nowJ = JalaliDate.now();
    return plannedExpenses
        .where((p) => !p.isCompleted && p.includeInMonthExpense)
        .where((p) {
          final pJ = JalaliDate.fromDateTime(p.dueDate);
          return pJ.year == nowJ.year && pJ.month == nowJ.month;
        })
        .fold(0.0, (acc, p) => acc + p.amount);
  }
  double get currentMonthTotalExpenseWithPlanned => currentMonthExpense + currentMonthPlannedExpenseTotal;
  Map<String, double> get exchangeRates => Map.unmodifiable(_exchangeRates);

  /// Returns conversion multiplier from [currencyCode] to the active base currency.
  double rateFor(String currencyCode) {
    if (currencyCode == _currency) return 1.0;
    final custom = _exchangeRates[currencyCode];
    if (custom != null && custom > 0) return custom;
    if (_currency == 'IRT' && currencyCode == 'IRR') return 0.1;
    if (_currency == 'IRR' && currencyCode == 'IRT') return 10.0;
    return 1.0;
  }

  /// Converts [amount] in [fromCurrency] into the active base currency.
  double convertToBaseCurrency(double amount, String fromCurrency) {
    return amount * rateFor(fromCurrency);
  }

  Future<void> setExchangeRate(String currencyCode, double rateToBase) async {
    if (rateToBase <= 0) return;
    _exchangeRates[currencyCode] = rateToBase;
    await _persistSettings();
    notifyListeners();
  }

  // Master lists
  List<AccountModel> get allAccounts => List.unmodifiable(_accounts);
  List<TransactionModel> get allTransactions => List.unmodifiable(_transactions);
  List<LoanModel> get allLoans => List.unmodifiable(_loans);

  // Google Drive Cloud Backup getters
  GoogleDriveService get googleDriveService => _googleDriveService;
  GoogleDriveBackupFrequency get googleDriveFrequency => _googleDriveService.frequency;
  DateTime? get lastGoogleDriveBackupDate => _googleDriveService.lastBackupDate;
  String? get lastGoogleDriveChecksum => _googleDriveService.lastChecksum;
  String? get lastGoogleDriveFileName => _googleDriveService.lastFileName;
  bool get isGoogleDriveLinked => _googleDriveService.isLinked;
  String? get googleDriveEmail => _googleDriveService.linkedAccountEmail;

  String get searchQuery => _searchQuery;
  String? get selectedCategoryFilter => _selectedCategoryFilter;
  TransactionType? get selectedTypeFilter => _selectedTypeFilter;
  JalaliDate get selectedCalendarMonth => _selectedCalendarMonth;

  BookModel get activeBook {
    return _books.firstWhere(
      (b) => b.id == _activeBookId,
      orElse: () => _books.isNotEmpty
          ? _books.first
          : BookModel(id: 'book_default', name: 'حساب شخصی', createdAt: DateTime.now()),
    );
  }

  // Liquid Balance (Total of accounts in active book included in total, converted to base currency)
  double get totalLiquidBalance {
    return accounts
        .where((a) => a.includeInTotal)
        .fold(0.0, (acc, a) => acc + convertToBaseCurrency(a.balance, a.currency));
  }

  // Net Worth (Liquid Balance + Net Assets + Receivables - Payables - Loans - CreditUsed)
  double get netWorth {
    double liquid = totalLiquidBalance;
    double assetsVal = totalAssetsValue;
    double receivable = totalDebtsReceivable;
    double payable = totalDebtsPayable;
    double loansDebt = loans.fold(0.0, (acc, l) => acc + l.remainingDebt);
    double creditDebt = totalCreditUsed;
    double commitAsset = totalCommitmentsAsset;
    double commitDebt = totalCommitmentsDebt;
    return liquid + assetsVal + receivable + commitAsset - payable - loansDebt - creditDebt - commitDebt;
  }

  double get totalAssetsValue {
    return assets.fold(0.0, (acc, a) => acc + a.totalCurrentValue);
  }

  double get totalDebtsReceivable {
    return people
        .where((p) => p.owesMe)
        .fold(0.0, (acc, p) => acc + p.debtBalance);
  }

  double get totalDebtsPayable {
    return people
        .where((p) => p.iOweThem)
        .fold(0.0, (acc, p) => acc + p.debtBalance.abs());
  }

  // Current Jalali Month Transactions in active book
  List<TransactionModel> get currentMonthTransactions {
    final nowJ = JalaliDate.now();
    return transactions.where((t) {
      final tJ = JalaliDate.fromDateTime(t.date);
      return tJ.year == nowJ.year && tJ.month == nowJ.month;
    }).toList();
  }

  double get currentMonthIncome {
    return currentMonthTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (acc, t) => acc + t.amount);
  }

  double get currentMonthExpense {
    return currentMonthTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (acc, t) => acc + t.amount);
  }

  double get currentMonthNetSavings => currentMonthIncome - currentMonthExpense;

  // Forecast for end of month
  MonthEndForecast get monthEndForecast {
    final nowJ = JalaliDate.now();
    double monthlyLoanObligations = loans.fold(0.0, (acc, l) => acc + l.installmentAmount);
    return FinancialMath.calculateMonthEndForecast(
      incomeSoFar: currentMonthIncome,
      fixedExpensesTotal: monthlyLoanObligations,
      variableExpensesSoFar: currentMonthExpense,
      currentDayOfMonth: nowJ.day,
      totalDaysInMonth: nowJ.monthDays,
    );
  }

  // Filtered Transactions
  List<TransactionModel> get filteredTransactions {
    return transactions.where((t) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchDesc = t.description?.toLowerCase().contains(query) ?? false;
        final cat = getCategoryById(t.categoryId);
        final matchCat = cat?.name.toLowerCase().contains(query) ?? false;
        if (!matchDesc && !matchCat) return false;
      }
      if (_selectedTypeFilter != null && t.type != _selectedTypeFilter) {
        return false;
      }
      if (_selectedCategoryFilter != null && t.categoryId != _selectedCategoryFilter) {
        return false;
      }
      final tJ = JalaliDate.fromDateTime(t.date);
      if (tJ.year != _selectedCalendarMonth.year || tJ.month != _selectedCalendarMonth.month) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Helpers
  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  AccountModel? getAccountById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  PersonModel? getPersonById(String id) {
    try {
      return _people.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // State loading
  void _loadState() {
    final settings = _storageService.loadSettings();
    _isDarkMode = settings['isDarkMode'] as bool? ?? true;
    _hasCompletedOnboarding = settings['hasCompletedOnboarding'] as bool? ?? true;
    _currency = settings['defaultCurrency'] as String? ?? 'IRT';
    _appLanguage = settings['appLanguage'] as String? ?? 'fa';
    _calendarType = settings['calendarType'] as String? ?? 'jalali';
    _isLoanNotificationEnabled = settings['isLoanNotificationEnabled'] as bool? ?? true;
    _loanNotificationLeadDays = settings['loanNotificationLeadDays'] as int? ?? 3;
    _monthlyBudget = (settings['monthlyBudget'] as num?)?.toDouble() ?? 0.0;
    _budgetRollover = settings['budgetRollover'] as bool? ?? false;
    final rawRates = settings['rates'];
    if (rawRates is Map) {
      _exchangeRates = {
        ..._defaultRatesToIrt,
        for (final entry in rawRates.entries)
          if (entry.value is num && (entry.value as num) > 0)
            entry.key.toString(): (entry.value as num).toDouble(),
      };
    } else {
      _exchangeRates = Map<String, double>.from(_defaultRatesToIrt);
    }

    final data = _storageService.loadAppData();
    _activeBookId = data['activeBookId'] as String? ?? 'book_default';

    _books = (data['books'] as List<dynamic>?)
            ?.map((e) => BookModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    if (_books.isEmpty) {
      _books = [
        BookModel(
          id: 'book_default',
          name: 'حساب شخصی',
          currency: _currency,
          isDefault: true,
          createdAt: DateTime.now(),
        ),
      ];
    }
    if (!_books.any((b) => b.id == _activeBookId)) {
      _activeBookId = _books.first.id;
    }

    _accounts = (data['accounts'] as List<dynamic>?)
            ?.map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _categories = (data['categories'] as List<dynamic>?)
            ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _transactions = (data['transactions'] as List<dynamic>?)
            ?.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _people = (data['people'] as List<dynamic>?)
            ?.map((e) => PersonModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _loans = (data['loans'] as List<dynamic>?)
            ?.map((e) => LoanModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _goals = (data['goals'] as List<dynamic>?)
            ?.map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _assets = (data['assets'] as List<dynamic>?)
            ?.map((e) => AssetModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _recurringRules = (data['recurringRules'] as List<dynamic>?)
            ?.map((e) => RecurringRuleModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _plannedExpenses = (data['plannedExpenses'] as List<dynamic>?)
            ?.map((e) => PlannedExpenseModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _creditWallets = (data['creditWallets'] as List<dynamic>?)
            ?.map((e) => CreditWalletModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _creditPlans = (data['creditPlans'] as List<dynamic>?)
            ?.map((e) => CreditPurchasePlan.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _commitments = (data['commitments'] as List<dynamic>?)
            ?.map((e) => CommitmentModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    _materializeDueRecurringRules(persistChanges: true);
    notifyListeners();
  }

  Future<void> _persist() async {
    final data = {
      'activeBookId': _activeBookId,
      'books': _books.map((e) => e.toJson()).toList(),
      'accounts': _accounts.map((e) => e.toJson()).toList(),
      'categories': _categories.map((e) => e.toJson()).toList(),
      'transactions': _transactions.map((e) => e.toJson()).toList(),
      'people': _people.map((e) => e.toJson()).toList(),
      'loans': _loans.map((e) => e.toJson()).toList(),
      'goals': _goals.map((e) => e.toJson()).toList(),
      'assets': _assets.map((e) => e.toJson()).toList(),
      'recurringRules': _recurringRules.map((e) => e.toJson()).toList(),
      'plannedExpenses': _plannedExpenses.map((e) => e.toJson()).toList(),
      'creditWallets': _creditWallets.map((e) => e.toJson()).toList(),
      'creditPlans': _creditPlans.map((e) => e.toJson()).toList(),
      'commitments': _commitments.map((e) => e.toJson()).toList(),
    };
    await _storageService.saveAppData(data);
  }

  Future<void> _persistSettings() async {
    final settings = _storageService.loadSettings();
    settings['isDarkMode'] = _isDarkMode;
    settings['hasCompletedOnboarding'] = _hasCompletedOnboarding;
    settings['defaultCurrency'] = _currency;
    settings['appLanguage'] = _appLanguage;
    settings['calendarType'] = _calendarType;
    settings['isLoanNotificationEnabled'] = _isLoanNotificationEnabled;
    settings['loanNotificationLeadDays'] = _loanNotificationLeadDays;
    settings['monthlyBudget'] = _monthlyBudget;
    settings['budgetRollover'] = _budgetRollover;
    settings['rates'] = _exchangeRates;
    await _storageService.saveSettings(settings);
  }

  // UI Actions
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _persistSettings();
    notifyListeners();
  }

  void setLanguage(String lang) {
    _appLanguage = lang;
    if (lang == 'fa') {
      _calendarType = 'jalali';
    } else if (lang == 'en') {
      _calendarType = 'gregorian';
    }
    _persistSettings();
    notifyListeners();
  }

  void setCalendarType(String cal) {
    _calendarType = cal;
    _persistSettings();
    notifyListeners();
  }

  void _syncNotifications() {
    NotificationService.instance.syncScheduledReminders(
      loans: _loans,
      plannedExpenses: _plannedExpenses,
      creditWallets: _creditWallets,
      creditPlans: _creditPlans,
      commitments: _commitments,
      loanNotificationsEnabled: _isLoanNotificationEnabled,
      loanLeadDays: _loanNotificationLeadDays,
      isPersian: _appLanguage == 'fa',
    );
  }

  void setLoanNotificationsEnabled(bool enabled) {
    _isLoanNotificationEnabled = enabled;
    _persistSettings();
    if (enabled) {
      NotificationService.instance.requestPermissions();
    }
    _syncNotifications();
    notifyListeners();
  }

  void setLoanNotificationLeadDays(int days) {
    _loanNotificationLeadDays = days;
    _persistSettings();
    _syncNotifications();
    notifyListeners();
  }

  void toggleBalanceVisibility() {
    _isBalanceHidden = !_isBalanceHidden;
    notifyListeners();
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    _persistSettings();
    notifyListeners();
  }

  void setCurrency(String newCurrency) {
    _currency = newCurrency;
    _persistSettings();
    notifyListeners();
  }

  void setMonthlyBudget(double budget) {
    _monthlyBudget = budget;
    _persistSettings();
    notifyListeners();
  }

  void setBudgetRollover(bool rollover) {
    _budgetRollover = rollover;
    _persistSettings();
    notifyListeners();
  }

  void switchBook(String bookId) {
    _activeBookId = bookId;
    _persist();
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategoryFilter(String? catId) {
    _selectedCategoryFilter = catId;
    notifyListeners();
  }

  void setTypeFilter(TransactionType? type) {
    _selectedTypeFilter = type;
    notifyListeners();
  }

  void setCalendarMonth(JalaliDate month) {
    _selectedCalendarMonth = month;
    notifyListeners();
  }

  // --- Recurring Rules & Bills Engine ---
  DateTime _nextDueForRule(RecurringRuleModel rule, DateTime from) {
    final step = rule.interval > 0 ? rule.interval : 1;
    switch (rule.frequency) {
      case RecurrenceFrequency.daily:
        return DateTime(from.year, from.month, from.day + step);
      case RecurrenceFrequency.weekly:
        return DateTime(from.year, from.month, from.day + (7 * step));
      case RecurrenceFrequency.monthly:
        final targetMonth = DateTime(from.year, from.month + step, 1);
        final daysInMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
        final desiredDay = (rule.dayOfMonth ?? from.day).clamp(1, daysInMonth);
        return DateTime(targetMonth.year, targetMonth.month, desiredDay);
      case RecurrenceFrequency.yearly:
        final targetMonth = DateTime(from.year + step, from.month, 1);
        final daysInMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
        final desiredDay = from.day.clamp(1, daysInMonth);
        return DateTime(targetMonth.year, targetMonth.month, desiredDay);
    }
  }

  bool _materializeDueRecurringRules({DateTime? now, bool persistChanges = true}) {
    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    bool changed = false;

    for (int i = 0; i < _recurringRules.length; i++) {
      var rule = _recurringRules[i];
      if (!rule.isActive) continue;
      final last = rule.lastTriggerDate;
      if (last == null) continue;

      var nextDue = _nextDueForRule(rule, last);
      int safety = 0;
      while (!nextDue.isAfter(todayDate) && safety < 24) {
        final tx = TransactionModel(
          id: 'tx_rec_${rule.id}_${nextDue.millisecondsSinceEpoch}_$safety',
          type: rule.type,
          amount: rule.amount,
          accountId: rule.accountId,
          categoryId: rule.categoryId,
          date: nextDue,
          jalaliDate: JalaliDate.fromDateTime(nextDue).formatShort(),
          description: rule.title,
          isRecurring: true,
          recurringRuleId: rule.id,
          bookId: rule.bookId,
        );
        _transactions.insert(0, tx);
        if (tx.type == TransactionType.expense) {
          _updateAccountBalance(tx.accountId, -tx.amount);
        } else if (tx.type == TransactionType.income) {
          _updateAccountBalance(tx.accountId, tx.amount);
        }
        rule = rule.copyWith(lastTriggerDate: nextDue);
        _recurringRules[i] = rule;
        nextDue = _nextDueForRule(rule, nextDue);
        changed = true;
        safety++;
      }
    }

    if (changed && persistChanges) {
      _persist();
    }
    return changed;
  }

  Future<int> processDueRecurringRules({DateTime? now}) async {
    final beforeCount = _transactions.length;
    final changed = _materializeDueRecurringRules(now: now, persistChanges: true);
    if (changed) {
      notifyListeners();
    }
    return _transactions.length - beforeCount;
  }

  Future<void> addRecurringRule(RecurringRuleModel rule) async {
    final scoped = (rule.bookId.isEmpty || rule.bookId == 'book_default') && _activeBookId != 'book_default'
        ? rule.copyWith(bookId: _activeBookId)
        : rule;
    _recurringRules.add(scoped);
    await _persist();
    notifyListeners();
  }

  Future<void> updateRecurringRule(RecurringRuleModel rule) async {
    final idx = _recurringRules.indexWhere((r) => r.id == rule.id);
    if (idx != -1) {
      _recurringRules[idx] = rule;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> toggleRecurringRule(String ruleId) async {
    final idx = _recurringRules.indexWhere((r) => r.id == ruleId);
    if (idx != -1) {
      final r = _recurringRules[idx];
      _recurringRules[idx] = r.copyWith(isActive: !r.isActive);
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteRecurringRule(String ruleId) async {
    _recurringRules.removeWhere((r) => r.id == ruleId);
    await _persist();
    notifyListeners();
  }

  // --- Planned / Upcoming Expenses & Reminders ---
  Future<void> addPlannedExpense(PlannedExpenseModel item) async {
    final scoped = (item.bookId.isEmpty || item.bookId == 'book_default') && _activeBookId != 'book_default'
        ? item.copyWith(bookId: _activeBookId)
        : item;
    _plannedExpenses.add(scoped);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> updatePlannedExpense(PlannedExpenseModel item) async {
    final idx = _plannedExpenses.indexWhere((p) => p.id == item.id);
    if (idx != -1) {
      _plannedExpenses[idx] = item;
      await _persist();
      _syncNotifications();
      notifyListeners();
    }
  }

  Future<void> deletePlannedExpense(String id) async {
    _plannedExpenses.removeWhere((p) => p.id == id);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> completePlannedExpense(String id, {DateTime? executedDate}) async {
    final idx = _plannedExpenses.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final item = _plannedExpenses[idx];
    if (item.isCompleted) return;

    final txDate = executedDate ?? DateTime.now();
    final tx = TransactionModel(
      id: 'tx_plan_${item.id}_${txDate.millisecondsSinceEpoch}',
      type: TransactionType.expense,
      amount: item.amount,
      accountId: item.accountId,
      categoryId: item.categoryId,
      date: txDate,
      jalaliDate: JalaliDate.fromDateTime(txDate).formatShort(),
      description: item.title,
      bookId: item.bookId,
    );
    _transactions.add(tx);
    if (item.accountId.isNotEmpty) {
      _updateAccountBalance(item.accountId, -item.amount);
    }
    _plannedExpenses[idx] = item.copyWith(isCompleted: true);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> triggerRecurringRuleNow(String ruleId) async {
    final idx = _recurringRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return;
    final rule = _recurringRules[idx];
    final now = DateTime.now();
    final tx = TransactionModel(
      id: 'tx_rec_${rule.id}_${now.millisecondsSinceEpoch}',
      type: rule.type,
      amount: rule.amount,
      accountId: rule.accountId,
      categoryId: rule.categoryId,
      date: now,
      jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
      description: rule.title,
      isRecurring: true,
      recurringRuleId: rule.id,
      bookId: rule.bookId,
    );
    await addTransaction(tx);
    _recurringRules[idx] = rule.copyWith(lastTriggerDate: now);
    await _persist();
    notifyListeners();
  }

  // --- Transactions ---
  Future<void> addTransaction(TransactionModel tx) async {
    final scopedTx = (tx.bookId.isEmpty || tx.bookId == 'book_default') && _activeBookId != 'book_default'
        ? tx.copyWith(bookId: _activeBookId)
        : tx;
    _transactions.insert(0, scopedTx);

    // Update Account Balances
    if (scopedTx.type == TransactionType.expense) {
      _updateAccountBalance(scopedTx.accountId, -scopedTx.amount);
    } else if (scopedTx.type == TransactionType.income) {
      _updateAccountBalance(scopedTx.accountId, scopedTx.amount);
    } else if (scopedTx.type == TransactionType.transfer && scopedTx.targetAccountId != null) {
      _updateAccountBalance(scopedTx.accountId, -scopedTx.amount);
      _updateAccountBalance(scopedTx.targetAccountId!, scopedTx.amount);
    } else if (scopedTx.type == TransactionType.debtRepayment && scopedTx.personId != null) {
      _updateAccountBalance(scopedTx.accountId, -scopedTx.amount);
      _adjustPersonDebt(scopedTx.personId!, scopedTx.amount);
    }

    await _persist();
    notifyListeners();
  }

  Future<void> deleteTransaction(String txId) async {
    final index = _transactions.indexWhere((t) => t.id == txId);
    if (index != -1) {
      final tx = _transactions[index];
      // Reverse balance change
      if (tx.type == TransactionType.expense) {
        _updateAccountBalance(tx.accountId, tx.amount);
      } else if (tx.type == TransactionType.income) {
        _updateAccountBalance(tx.accountId, -tx.amount);
      } else if (tx.type == TransactionType.transfer && tx.targetAccountId != null) {
        _updateAccountBalance(tx.accountId, tx.amount);
        _updateAccountBalance(tx.targetAccountId!, -tx.amount);
      } else if (tx.type == TransactionType.debtRepayment && tx.personId != null) {
        _updateAccountBalance(tx.accountId, tx.amount);
        _adjustPersonDebt(tx.personId!, -tx.amount);
      }

      _transactions.removeAt(index);
      await _persist();
      notifyListeners();
    }
  }

  void _updateAccountBalance(String accountId, double delta) {
    final idx = _accounts.indexWhere((a) => a.id == accountId);
    if (idx != -1) {
      final acc = _accounts[idx];
      _accounts[idx] = acc.copyWith(balance: acc.balance + delta);
    }
  }

  void _adjustPersonDebt(String personId, double amountPaid) {
    final idx = _people.indexWhere((p) => p.id == personId);
    if (idx != -1) {
      final p = _people[idx];
      // If I owed them (negative), paying reduces the debt closer to 0
      double newBal = p.debtBalance;
      if (p.debtBalance < 0) {
        newBal += amountPaid;
      } else {
        newBal -= amountPaid;
      }
      _people[idx] = p.copyWith(debtBalance: newBal);
    }
  }

  // --- Accounts ---
  Future<void> addAccount(AccountModel account) async {
    final scopedAcc = (account.bookId.isEmpty || account.bookId == 'book_default') && _activeBookId != 'book_default'
        ? account.copyWith(bookId: _activeBookId)
        : account;
    _accounts.add(scopedAcc);
    await _persist();
    notifyListeners();
  }

  Future<void> updateAccount(AccountModel account) async {
    final idx = _accounts.indexWhere((a) => a.id == account.id);
    if (idx != -1) {
      _accounts[idx] = account;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteAccount(String accountId) async {
    _accounts.removeWhere((a) => a.id == accountId);
    await _persist();
    notifyListeners();
  }

  // --- Categories ---
  Future<void> addCategory(CategoryModel category) async {
    _categories.add(category);
    await _persist();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel category) async {
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx != -1) {
      _categories[idx] = category;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
    await _persist();
    notifyListeners();
  }

  // --- People & Debts ---
  Future<void> addPerson(PersonModel person) async {
    final scopedPerson = (person.bookId.isEmpty || person.bookId == 'book_default') && _activeBookId != 'book_default'
        ? person.copyWith(bookId: _activeBookId)
        : person;
    _people.add(scopedPerson);
    await _persist();
    notifyListeners();
  }

  Future<void> updatePerson(PersonModel person) async {
    final idx = _people.indexWhere((p) => p.id == person.id);
    if (idx != -1) {
      _people[idx] = person;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deletePerson(String personId) async {
    _people.removeWhere((p) => p.id == personId);
    await _persist();
    notifyListeners();
  }

  Future<void> settlePersonDebt(String personId) async {
    final idx = _people.indexWhere((p) => p.id == personId);
    if (idx != -1) {
      final p = _people[idx];
      _people[idx] = p.copyWith(debtBalance: 0.0);
      await _persist();
      notifyListeners();
    }
  }

  // --- Credit Wallets & BNPL (SnappPay / DigiPay / TorobPay / Tapsi) ---
  Future<void> addCreditWallet(CreditWalletModel wallet) async {
    final scoped = (wallet.bookId.isEmpty || wallet.bookId == 'book_default') && _activeBookId != 'book_default'
        ? wallet.copyWith(bookId: _activeBookId)
        : wallet;
    _creditWallets.add(scoped);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> updateCreditWallet(CreditWalletModel wallet) async {
    final idx = _creditWallets.indexWhere((w) => w.id == wallet.id);
    if (idx != -1) {
      _creditWallets[idx] = wallet;
      await _persist();
      _syncNotifications();
      notifyListeners();
    }
  }

  Future<void> deleteCreditWallet(String walletId) async {
    _creditWallets.removeWhere((w) => w.id == walletId);
    _creditPlans.removeWhere((p) => p.walletId == walletId);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> recordCreditPurchase({
    required String walletId,
    required String title,
    required double totalAmount,
    required int installmentsCount,
    required String categoryId,
    String? firstInstallmentBankAccountId,
    DateTime? date,
  }) async {
    final wIdx = _creditWallets.indexWhere((w) => w.id == walletId);
    if (wIdx == -1 || totalAmount <= 0) return;

    final wallet = _creditWallets[wIdx];
    final txDate = date ?? DateTime.now();
    final safeInstallments = installmentsCount < 1 ? 1 : installmentsCount;
    final hasUpfrontFirst = safeInstallments > 1 &&
        firstInstallmentBankAccountId != null &&
        firstInstallmentBankAccountId.isNotEmpty;
    final perInstallment = totalAmount / safeInstallments;
    final creditDebtAdded = hasUpfrontFirst ? (totalAmount - perInstallment) : totalAmount;

    _creditWallets[wIdx] = wallet.copyWith(
      usedCredit: wallet.usedCredit + creditDebtAdded,
    );

    if (hasUpfrontFirst) {
      _updateAccountBalance(firstInstallmentBankAccountId, -perInstallment);
    }

    final plan = CreditPurchasePlan(
      id: 'cplan_${DateTime.now().millisecondsSinceEpoch}',
      walletId: wallet.id,
      title: title,
      totalAmount: totalAmount,
      totalInstallments: safeInstallments,
      paidInstallments: hasUpfrontFirst ? 1 : 0,
      createdAt: txDate,
      nextDueDate: wallet.computeNextDueDate(txDate, monthOffset: 1),
      bookId: wallet.bookId,
    );
    _creditPlans.add(plan);

    final tx = TransactionModel(
      id: 'tx_credit_${DateTime.now().millisecondsSinceEpoch}',
      type: TransactionType.expense,
      amount: totalAmount,
      accountId: '',
      categoryId: categoryId,
      date: txDate,
      jalaliDate: JalaliDate.fromDateTime(txDate).formatShort(),
      description: '$title (${wallet.name})',
      bookId: wallet.bookId,
    );
    _transactions.add(tx);

    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> settleCreditInstallment({
    required String walletId,
    String? planId,
    required double amount,
    required String fromBankAccountId,
  }) async {
    final wIdx = _creditWallets.indexWhere((w) => w.id == walletId);
    if (wIdx == -1 || amount <= 0) return;

    final wallet = _creditWallets[wIdx];
    final payAmount = amount > wallet.usedCredit && wallet.usedCredit > 0 ? wallet.usedCredit : amount;

    if (fromBankAccountId.isNotEmpty) {
      _updateAccountBalance(fromBankAccountId, -payAmount);
    }

    _creditWallets[wIdx] = wallet.copyWith(
      usedCredit: (wallet.usedCredit - payAmount).clamp(0.0, double.infinity),
    );

    if (planId != null) {
      final pIdx = _creditPlans.indexWhere((p) => p.id == planId);
      if (pIdx != -1) {
        final plan = _creditPlans[pIdx];
        if (!plan.isFullyPaid) {
          int advance = 0;
          if (payAmount >= plan.remainingAmount - 0.01) {
            advance = plan.remainingInstallments;
          } else if (plan.installmentAmount > 0 && payAmount >= plan.installmentAmount - 0.01) {
            advance = (payAmount / plan.installmentAmount).floor().clamp(1, plan.remainingInstallments);
          }
          if (advance > 0) {
            final nextPaid = (plan.paidInstallments + advance).clamp(0, plan.totalInstallments);
            _creditPlans[pIdx] = plan.copyWith(
              paidInstallments: nextPaid,
              nextDueDate: wallet.computeNextDueDate(plan.nextDueDate, monthOffset: advance),
            );
          }
        }
      }
    }

    final now = DateTime.now();
    _transactions.add(
      TransactionModel(
        id: 'tx_csettle_${now.millisecondsSinceEpoch}',
        type: TransactionType.transfer,
        amount: payAmount,
        accountId: fromBankAccountId,
        targetAccountId: wallet.id,
        categoryId: 'cat_transfer',
        date: now,
        jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
        description: '${_appLanguage == 'fa' ? 'تسویه اعتبار' : 'Credit Settlement'}: ${wallet.name}',
        bookId: wallet.bookId,
      ),
    );

    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> settleFullWalletStatement({
    required String walletId,
    required String fromBankAccountId,
  }) async {
    final wIdx = _creditWallets.indexWhere((w) => w.id == walletId);
    if (wIdx == -1) return;
    final wallet = _creditWallets[wIdx];
    if (wallet.usedCredit <= 0) return;

    final payAmount = wallet.usedCredit;
    if (fromBankAccountId.isNotEmpty) {
      _updateAccountBalance(fromBankAccountId, -payAmount);
    }

    _creditWallets[wIdx] = wallet.copyWith(usedCredit: 0.0);
    for (int i = 0; i < _creditPlans.length; i++) {
      if (_creditPlans[i].walletId == walletId && !_creditPlans[i].isFullyPaid) {
        _creditPlans[i] = _creditPlans[i].copyWith(
          paidInstallments: _creditPlans[i].totalInstallments,
        );
      }
    }

    final now = DateTime.now();
    _transactions.add(
      TransactionModel(
        id: 'tx_cfull_${now.millisecondsSinceEpoch}',
        type: TransactionType.transfer,
        amount: payAmount,
        accountId: fromBankAccountId,
        targetAccountId: wallet.id,
        categoryId: 'cat_transfer',
        date: now,
        jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
        description: '${_appLanguage == 'fa' ? 'تسویه کامل صورت‌حساب' : 'Full Credit Settlement'}: ${wallet.name}',
        bookId: wallet.bookId,
      ),
    );

    await _persist();
    _syncNotifications();
    notifyListeners();
  }


  /// Directly sets paid installment count on a credit purchase plan (for interactive
  /// schedule toggling: mark paid or unmark/undo), updating wallet usedCredit & nextDueDate.
  Future<void> setCreditPlanPaidInstallments(String planId, int paidInstallments) async {
    final pIdx = _creditPlans.indexWhere((p) => p.id == planId);
    if (pIdx == -1) return;
    final plan = _creditPlans[pIdx];
    final clamped = paidInstallments.clamp(0, plan.totalInstallments);
    if (clamped == plan.paidInstallments) return;

    final wIdx = _creditWallets.indexWhere((w) => w.id == plan.walletId);
    final delta = clamped - plan.paidInstallments;

    DateTime nextDue = plan.nextDueDate;
    if (wIdx != -1) {
      final wallet = _creditWallets[wIdx];
      final updatedUsed = (wallet.usedCredit - (delta * plan.installmentAmount))
          .clamp(0.0, wallet.creditLimit > 0 ? wallet.creditLimit * 10 : double.infinity);
      _creditWallets[wIdx] = wallet.copyWith(usedCredit: updatedUsed);
      nextDue = wallet.computeNextDueDate(plan.createdAt, monthOffset: clamped == 0 ? 1 : clamped);
    }

    _creditPlans[pIdx] = plan.copyWith(
      paidInstallments: clamped,
      nextDueDate: nextDue,
    );

    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  // --- Commitments & Family Funds (اقساط و تعهدات) ---
  Future<void> addCommitment(CommitmentModel item, {bool deductUpfrontFromAccount = false}) async {
    final scoped = (item.bookId.isEmpty || item.bookId == 'book_default') && _activeBookId != 'book_default'
        ? item.copyWith(bookId: _activeBookId)
        : item;
    _commitments.add(scoped);

    if (deductUpfrontFromAccount &&
        scoped.upfrontPayment > 0 &&
        scoped.defaultAccountId != null &&
        scoped.defaultAccountId!.isNotEmpty) {
      _updateAccountBalance(scoped.defaultAccountId!, -scoped.upfrontPayment);
      _transactions.add(
        TransactionModel(
          id: 'tx_com_up_${DateTime.now().millisecondsSinceEpoch}',
          type: TransactionType.expense,
          amount: scoped.upfrontPayment,
          accountId: scoped.defaultAccountId!,
          categoryId: scoped.categoryId,
          date: scoped.startDate,
          jalaliDate: JalaliDate.fromDateTime(scoped.startDate).formatShort(),
          description: '${_appLanguage == 'fa' ? 'پیش‌پرداخت' : 'Upfront'}: ${scoped.title}',
          bookId: scoped.bookId,
        ),
      );
    }

    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> updateCommitment(CommitmentModel item) async {
    final idx = _commitments.indexWhere((c) => c.id == item.id);
    if (idx != -1) {
      _commitments[idx] = item;
      await _persist();
      _syncNotifications();
      notifyListeners();
    }
  }

  Future<void> deleteCommitment(String id) async {
    _commitments.removeWhere((c) => c.id == id);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> toggleCommitmentInstallment(String commitmentId, int installmentIndex) async {
    final cIdx = _commitments.indexWhere((c) => c.id == commitmentId);
    if (cIdx == -1) return;
    final commitment = _commitments[cIdx];
    final updated = commitment.installments.map((inst) {
      if (inst.index != installmentIndex) return inst;
      final nextPaid = !inst.isPaid;
      return inst.copyWith(
        isPaid: nextPaid,
        paidDate: nextPaid ? DateTime.now() : null,
        clearPaidDate: !nextPaid,
      );
    }).toList();
    _commitments[cIdx] = commitment.copyWith(installments: updated);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> updateCommitmentInstallmentAmount(
    String commitmentId,
    int installmentIndex,
    double newAmount,
  ) async {
    if (newAmount <= 0) return;
    final cIdx = _commitments.indexWhere((c) => c.id == commitmentId);
    if (cIdx == -1) return;
    final commitment = _commitments[cIdx];
    final updated = commitment.installments.map((inst) {
      if (inst.index != installmentIndex) return inst;
      return inst.copyWith(amount: newAmount);
    }).toList();
    _commitments[cIdx] = commitment.copyWith(installments: updated);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> payCommitmentInstallment({
    required String commitmentId,
    required int installmentIndex,
    required double customAmount,
    required String fromAccountId,
  }) async {
    if (customAmount <= 0) return;
    final cIdx = _commitments.indexWhere((c) => c.id == commitmentId);
    if (cIdx == -1) return;
    final commitment = _commitments[cIdx];
    final now = DateTime.now();

    if (fromAccountId.isNotEmpty) {
      _updateAccountBalance(fromAccountId, -customAmount);
      _transactions.add(
        TransactionModel(
          id: 'tx_com_${commitment.id}_${installmentIndex}_${now.millisecondsSinceEpoch}',
          type: TransactionType.expense,
          amount: customAmount,
          accountId: fromAccountId,
          categoryId: commitment.categoryId,
          date: now,
          jalaliDate: JalaliDate.fromDateTime(now).formatShort(),
          description: '${commitment.title} (${_appLanguage == 'fa' ? 'قسط' : 'Inst.'} $installmentIndex)',
          bookId: commitment.bookId,
        ),
      );
    }

    final updated = commitment.installments.map((inst) {
      if (inst.index != installmentIndex) return inst;
      return inst.copyWith(
        amount: customAmount,
        isPaid: true,
        paidDate: now,
        accountId: fromAccountId,
      );
    }).toList();

    _commitments[cIdx] = commitment.copyWith(installments: updated);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> markFamilyFundWon({
    required String commitmentId,
    required String toAccountId,
    double? potAmount,
    DateTime? wonDate,
  }) async {
    final cIdx = _commitments.indexWhere((c) => c.id == commitmentId);
    if (cIdx == -1) return;
    final commitment = _commitments[cIdx];
    if (commitment.type != CommitmentType.familyFund) return;

    final amount = potAmount ?? commitment.totalPotAmount;
    final date = wonDate ?? DateTime.now();

    if (amount > 0 && toAccountId.isNotEmpty) {
      _updateAccountBalance(toAccountId, amount);
      _transactions.add(
        TransactionModel(
          id: 'tx_fund_win_${commitment.id}_${date.millisecondsSinceEpoch}',
          type: TransactionType.income,
          amount: amount,
          accountId: toAccountId,
          categoryId: 'cat_other_inc',
          date: date,
          jalaliDate: JalaliDate.fromDateTime(date).formatShort(),
          description: '${_appLanguage == 'fa' ? 'دریافت قرعه صندوق' : 'Family Fund Payout'}: ${commitment.title}',
          bookId: commitment.bookId,
        ),
      );
    }

    _commitments[cIdx] = commitment.copyWith(
      hasWon: true,
      totalPotAmount: amount,
      wonDate: date,
      wonAccountId: toAccountId,
    );
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  // --- Loans ---
  Future<void> addLoan(LoanModel loan) async {
    final scopedLoan = (loan.bookId.isEmpty || loan.bookId == 'book_default') && _activeBookId != 'book_default'
        ? loan.copyWith(bookId: _activeBookId)
        : loan;
    _loans.add(scopedLoan);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> updateLoan(LoanModel loan) async {
    final idx = _loans.indexWhere((l) => l.id == loan.id);
    if (idx != -1) {
      _loans[idx] = loan;
      await _persist();
      _syncNotifications();
      notifyListeners();
    }
  }

  Future<void> deleteLoan(String loanId) async {
    _loans.removeWhere((l) => l.id == loanId);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> payLoanInstallment(String loanId, {String? accountId}) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      final l = _loans[idx];
      if (l.paidInstallments < l.totalInstallments) {
        final targetAccountId = accountId ?? l.accountId;
        _loans[idx] = l.copyWith(
          paidInstallments: l.paidInstallments + 1,
          accountId: targetAccountId,
        );
        if (targetAccountId != null && targetAccountId.isNotEmpty) {
          _updateAccountBalance(targetAccountId, -l.installmentAmount);
        }
        await _persist();
        _syncNotifications();
        notifyListeners();
      }
    }
  }

  /// Directly sets the paid installment count (e.g. from the amortization schedule),
  /// clamped to [0, totalInstallments].
  Future<void> setLoanPaidInstallments(String loanId, int paidInstallments) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final l = _loans[idx];
    final clamped = paidInstallments.clamp(0, l.totalInstallments);
    if (clamped == l.paidInstallments) return;
    _loans[idx] = l.copyWith(paidInstallments: clamped);
    await _persist();
    _syncNotifications();
    notifyListeners();
  }

  // --- Goals ---
  Future<void> addGoal(GoalModel goal) async {
    final scopedGoal = (goal.bookId.isEmpty || goal.bookId == 'book_default') && _activeBookId != 'book_default'
        ? goal.copyWith(bookId: _activeBookId)
        : goal;
    _goals.add(scopedGoal);
    await _persist();
    notifyListeners();
  }

  Future<void> updateGoal(GoalModel goal) async {
    final idx = _goals.indexWhere((g) => g.id == goal.id);
    if (idx != -1) {
      _goals[idx] = goal;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteGoal(String goalId) async {
    _goals.removeWhere((g) => g.id == goalId);
    await _persist();
    notifyListeners();
  }

  Future<void> depositToGoal(String goalId, double amount, {String? accountId}) async {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx != -1) {
      final g = _goals[idx];
      _goals[idx] = g.copyWith(currentAmount: g.currentAmount + amount);
      if (accountId != null) {
        _updateAccountBalance(accountId, -amount);
      }
      await _persist();
      notifyListeners();
    }
  }

  // --- Assets ---
  Future<void> addAsset(AssetModel asset) async {
    final scopedAsset = (asset.bookId.isEmpty || asset.bookId == 'book_default') && _activeBookId != 'book_default'
        ? asset.copyWith(bookId: _activeBookId)
        : asset;
    _assets.add(scopedAsset);
    await _persist();
    notifyListeners();
  }

  Future<void> updateAsset(AssetModel asset) async {
    final idx = _assets.indexWhere((a) => a.id == asset.id);
    if (idx != -1) {
      _assets[idx] = asset;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteAsset(String assetId) async {
    _assets.removeWhere((a) => a.id == assetId);
    await _persist();
    notifyListeners();
  }

  Future<void> updateAssetPrice(String assetId, double newUnitPrice) async {
    final idx = _assets.indexWhere((a) => a.id == assetId);
    if (idx != -1) {
      _assets[idx] = _assets[idx].copyWith(unitCurrentPrice: newUnitPrice);
      await _persist();
      notifyListeners();
    }
  }

  // --- Books ---
  Future<void> addBook(String name) async {
    final newBook = BookModel(
      id: 'book_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      currency: _currency,
      isDefault: false,
      createdAt: DateTime.now(),
    );
    _books.add(newBook);
    _activeBookId = newBook.id;
    await _persist();
    notifyListeners();
  }

  // --- Google Drive Cloud Backup ---
  String? get googleDriveApiToken => _googleDriveService.apiAccessToken;

  Future<void> setGoogleDriveApiToken(String? token) async {
    await _googleDriveService.setApiAccessToken(token);
    notifyListeners();
  }

  Future<void> setGoogleDriveFrequency(GoogleDriveBackupFrequency freq) async {
    await _googleDriveService.setFrequency(freq);
    notifyListeners();
  }

  Future<void> linkGoogleDrive(String email) async {
    await _googleDriveService.linkGoogleAccount(email);
    notifyListeners();
  }

  Future<void> disconnectGoogleDrive() async {
    await _googleDriveService.disconnectGoogleAccount();
    notifyListeners();
  }

  Future<GoogleDriveBackupResult> backupToGoogleDrive() async {
    final backupData = exportBackup();
    final result = await _googleDriveService.uploadBackupAndShare(
      appDataJson: backupData,
      accountEmail: _googleDriveService.linkedAccountEmail,
    );
    notifyListeners();
    return result;
  }

  /// Picks and parses a backup file from Google Drive or device, validating checksum and extracting stats
  Future<GoogleDriveRestoreResult> pickBackupFilePreview() async {
    return await _googleDriveService.pickAndLoadBackupFile();
  }

  /// Loads and parses a backup file from local history path
  Future<GoogleDriveRestoreResult> loadBackupFileFromPath(String path) async {
    return await _googleDriveService.loadBackupFromFilePath(path);
  }

  /// Previews the latest cached backup snapshot
  Future<GoogleDriveRestoreResult?> loadLatestBackupSnapshotPreview() async {
    final payload = await _googleDriveService.downloadLatestBackup();
    if (payload == null || payload.isEmpty) return null;
    return _googleDriveService.parseAndValidateBackupContent(
      payload,
      fileName: _googleDriveService.lastFileName ?? 'latest_backup.json',
    );
  }

  /// Applies verified backup payload to live database and reloads state
  bool applyBackupRestore(String payload) {
    final ok = importBackup(payload);
    if (ok) {
      notifyListeners();
    }
    return ok;
  }

  List<Map<String, dynamic>> getBackupHistory() {
    return _googleDriveService.getBackupHistory();
  }

  Future<void> deleteBackupHistoryItem(int index) async {
    await _googleDriveService.deleteBackupHistoryItem(index);
    notifyListeners();
  }

  Future<GoogleDriveRestoreResult> pickAndRestoreFromDriveOrFile() async {
    final result = await _googleDriveService.pickAndLoadBackupFile();
    if (result.success && result.payload != null) {
      final ok = importBackup(result.payload!);
      if (ok) {
        notifyListeners();
        return GoogleDriveRestoreResult(
          success: true,
          message: result.message,
          fileName: result.fileName,
          payload: result.payload,
          previewStats: result.previewStats,
        );
      } else {
        return GoogleDriveRestoreResult(
          success: false,
          message: 'خطا در بارگذاری ساختار داده‌های پشتیبان در برنامه.',
        );
      }
    }
    return result;
  }

  Future<GoogleDriveBackupResult?> checkAndRunScheduledGoogleDriveBackup() async {
    if (!_googleDriveService.isBackupDue()) return null;
    try {
      final result = await _googleDriveService.runScheduledBackupIfDue(
        appDataJson: exportBackup(),
      );
      if (result != null && result.success) {
        notifyListeners();
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  /// Lists backup files stored on Google Drive when an API access token is configured.
  Future<List<Map<String, dynamic>>> listDriveApiBackups() async {
    final token = _googleDriveService.apiAccessToken;
    if (token == null || token.isEmpty) return [];
    return await _googleDriveService.listDriveApiBackups(token);
  }

  /// Downloads and validates a specific Google Drive backup file for restore preview.
  Future<GoogleDriveRestoreResult> previewDriveApiBackup(
    String fileId, {
    String? fileName,
  }) async {
    final token = _googleDriveService.apiAccessToken;
    if (token == null || token.isEmpty) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'توکن دسترسی گوگل درایو تنظیم نشده است.',
      );
    }
    final content = await _googleDriveService.downloadDriveApiFile(token, fileId);
    if (content == null || content.isEmpty) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'خطا در دانلود فایل از گوگل درایو.',
      );
    }
    return _googleDriveService.parseAndValidateBackupContent(
      content,
      fileName: fileName,
    );
  }

  Future<bool> restoreFromGoogleDrive() async {
    final payload = await _googleDriveService.downloadLatestBackup();
    if (payload == null || payload.isEmpty) return false;
    final success = importBackup(payload);
    return success;
  }

  // --- Backup & Restore ---
  String exportBackup() => _storageService.exportBackup();

  Future<LocalBackupSaveResult> saveLocalBackupToDevice({required String dialogTitle}) async {
    return await _localBackupService.saveBackupToDevice(
      exportBackup(),
      dialogTitle: dialogTitle,
    );
  }

  Future<LocalBackupFileInfo> saveLocalBackupToArchive() async {
    return await _localBackupService.saveBackupToLocalArchive(exportBackup());
  }

  Future<LocalBackupFileInfo> shareLocalBackupFile({String? subject, String? text}) async {
    return await _localBackupService.shareBackupFile(
      exportBackup(),
      subject: subject,
      text: text,
    );
  }

  Future<List<LocalBackupFileInfo>> listLocalBackups() async {
    return await _localBackupService.listLocalBackups();
  }

  Future<bool> deleteLocalBackup(String filePath) async {
    return await _localBackupService.deleteLocalBackup(filePath);
  }

  GoogleDriveRestoreResult previewBackupContent(String content, {String? fileName}) {
    return _googleDriveService.parseAndValidateBackupContent(content, fileName: fileName);
  }

  bool importBackup(String backupJson) {
    final success = _storageService.importBackup(backupJson);
    if (success) {
      _loadState();
    }
    return success;
  }

  Future<void> resetAllData() async {
    await _storageService.resetToDefaults();
    _loadState();
  }
}
