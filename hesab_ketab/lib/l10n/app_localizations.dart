import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get understood;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @sourceAccount.
  ///
  /// In en, this message translates to:
  /// **'Source Account'**
  String get sourceAccount;

  /// No description provided for @destAccount.
  ///
  /// In en, this message translates to:
  /// **'Destination Account'**
  String get destAccount;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Liquid Balance'**
  String get totalBalance;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get netWorth;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @debt.
  ///
  /// In en, this message translates to:
  /// **'Debt & Loan'**
  String get debt;

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts & Cards'**
  String get accounts;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New Account'**
  String get newAccount;

  /// No description provided for @newTransaction.
  ///
  /// In en, this message translates to:
  /// **'New Transaction'**
  String get newTransaction;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get editAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this account?'**
  String get deleteAccountConfirm;

  /// No description provided for @includeInTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Include in Total Balance'**
  String get includeInTotalBalance;

  /// No description provided for @createNewBook.
  ///
  /// In en, this message translates to:
  /// **'Create New Ledger'**
  String get createNewBook;

  /// No description provided for @manageAllBooks.
  ///
  /// In en, this message translates to:
  /// **'Manage All Ledgers'**
  String get manageAllBooks;

  /// No description provided for @addNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Add New Account'**
  String get addNewAccount;

  /// No description provided for @addNewBook.
  ///
  /// In en, this message translates to:
  /// **'Add New Ledger'**
  String get addNewBook;

  /// No description provided for @bookName.
  ///
  /// In en, this message translates to:
  /// **'Ledger Name'**
  String get bookName;

  /// No description provided for @bookNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ledger name (e.g. Work, Family)'**
  String get bookNamePlaceholder;

  /// No description provided for @bookCreated.
  ///
  /// In en, this message translates to:
  /// **'Ledger created successfully'**
  String get bookCreated;

  /// No description provided for @defaultBookName.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get defaultBookName;

  /// No description provided for @viewAllTransactions.
  ///
  /// In en, this message translates to:
  /// **'View All Transactions'**
  String get viewAllTransactions;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumber;

  /// No description provided for @bankAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account or Bank Name'**
  String get bankAccountName;

  /// No description provided for @cardOptional.
  ///
  /// In en, this message translates to:
  /// **'Card Number (Optional)'**
  String get cardOptional;

  /// No description provided for @thisMonthIncome.
  ///
  /// In en, this message translates to:
  /// **'This Month Income'**
  String get thisMonthIncome;

  /// No description provided for @thisMonthExpense.
  ///
  /// In en, this message translates to:
  /// **'This Month Expenses'**
  String get thisMonthExpense;

  /// No description provided for @monthEndForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Month-End Forecast'**
  String get monthEndForecastTitle;

  /// No description provided for @potentialDeficit.
  ///
  /// In en, this message translates to:
  /// **'Potential Deficit'**
  String get potentialDeficit;

  /// No description provided for @potentialSavings.
  ///
  /// In en, this message translates to:
  /// **'Potential Savings'**
  String get potentialSavings;

  /// No description provided for @estimatedNet.
  ///
  /// In en, this message translates to:
  /// **'Estimated Net'**
  String get estimatedNet;

  /// No description provided for @specializedTools.
  ///
  /// In en, this message translates to:
  /// **'Specialized Tools'**
  String get specializedTools;

  /// No description provided for @loansAndInstallments.
  ///
  /// In en, this message translates to:
  /// **'Loans & Installments'**
  String get loansAndInstallments;

  /// No description provided for @calcRealApr.
  ///
  /// In en, this message translates to:
  /// **'True APR Calculator'**
  String get calcRealApr;

  /// No description provided for @debtSimulator.
  ///
  /// In en, this message translates to:
  /// **'Debt Simulator'**
  String get debtSimulator;

  /// No description provided for @snowballAndAvalanche.
  ///
  /// In en, this message translates to:
  /// **'Snowball & Avalanche'**
  String get snowballAndAvalanche;

  /// No description provided for @latestTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get latestTransactions;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noTransactionsInBook.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this ledger yet'**
  String get noTransactionsInBook;

  /// No description provided for @noAccountsInBook.
  ///
  /// In en, this message translates to:
  /// **'No accounts in this ledger yet'**
  String get noAccountsInBook;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get addAccount;

  /// No description provided for @transactionItem.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionItem;

  /// No description provided for @accountsCount.
  ///
  /// In en, this message translates to:
  /// **'accounts'**
  String get accountsCount;

  /// No description provided for @liquidAndCards.
  ///
  /// In en, this message translates to:
  /// **'Cash & Cards Balance'**
  String get liquidAndCards;

  /// No description provided for @showBalance.
  ///
  /// In en, this message translates to:
  /// **'Show Balance'**
  String get showBalance;

  /// No description provided for @hideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide Balance'**
  String get hideBalance;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'Application Settings'**
  String get appSettings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @calendarType.
  ///
  /// In en, this message translates to:
  /// **'Calendar System'**
  String get calendarType;

  /// No description provided for @calendarJalali.
  ///
  /// In en, this message translates to:
  /// **'Solar Hijri (Jalali)'**
  String get calendarJalali;

  /// No description provided for @calendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get calendarGregorian;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get currency;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get security;

  /// No description provided for @pinLock.
  ///
  /// In en, this message translates to:
  /// **'PIN Code Security'**
  String get pinLock;

  /// No description provided for @pinLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Set 4-Digit Security PIN'**
  String get pinLockTitle;

  /// No description provided for @pinEnabled.
  ///
  /// In en, this message translates to:
  /// **'PIN code successfully activated'**
  String get pinEnabled;

  /// No description provided for @pinDisabled.
  ///
  /// In en, this message translates to:
  /// **'PIN code disabled'**
  String get pinDisabled;

  /// No description provided for @confirmAndSave.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Save'**
  String get confirmAndSave;

  /// No description provided for @biometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometric Authentication'**
  String get biometrics;

  /// No description provided for @booksManagement.
  ///
  /// In en, this message translates to:
  /// **'Ledger Books Management'**
  String get booksManagement;

  /// No description provided for @defaultCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation Currency'**
  String get defaultCurrencyTitle;

  /// No description provided for @settingsAndModules.
  ///
  /// In en, this message translates to:
  /// **'Settings & Modules'**
  String get settingsAndModules;

  /// No description provided for @appearanceAndCurrency.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Currency'**
  String get appearanceAndCurrency;

  /// No description provided for @calendarAndDate.
  ///
  /// In en, this message translates to:
  /// **'Calendar System'**
  String get calendarAndDate;

  /// No description provided for @jalaliFull.
  ///
  /// In en, this message translates to:
  /// **'Solar Hijri (Jalali)'**
  String get jalaliFull;

  /// No description provided for @gregorianFull.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorianFull;

  /// No description provided for @notificationsAndDueReminders.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Due Reminders'**
  String get notificationsAndDueReminders;

  /// No description provided for @loanDueReminderActive.
  ///
  /// In en, this message translates to:
  /// **'Active - Reminders sent prior to due date'**
  String get loanDueReminderActive;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @reminderTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Days before due date to send reminder notification'**
  String get reminderTimeDesc;

  /// No description provided for @pinCodeActive.
  ///
  /// In en, this message translates to:
  /// **'PIN security is active'**
  String get pinCodeActive;

  /// No description provided for @fingerprintUnlock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / Biometric Unlock'**
  String get fingerprintUnlock;

  /// No description provided for @googleDriveSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Drive Cloud Backup'**
  String get googleDriveSectionTitle;

  /// No description provided for @googleDriveSyncDesc.
  ///
  /// In en, this message translates to:
  /// **'Secure automated encrypted backup sync'**
  String get googleDriveSyncDesc;

  /// No description provided for @connectedGmailAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Gmail Account'**
  String get connectedGmailAccount;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connectAccount.
  ///
  /// In en, this message translates to:
  /// **'Connect Account'**
  String get connectAccount;

  /// No description provided for @storagePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Storage Path:'**
  String get storagePathLabel;

  /// No description provided for @autoSyncPeriod.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup Frequency:'**
  String get autoSyncPeriod;

  /// No description provided for @lastSyncInDrive.
  ///
  /// In en, this message translates to:
  /// **'Last Cloud Backup:'**
  String get lastSyncInDrive;

  /// No description provided for @notDoneYet.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get notDoneYet;

  /// No description provided for @sha256HashLabel.
  ///
  /// In en, this message translates to:
  /// **'SHA-256 Checksum:'**
  String get sha256HashLabel;

  /// No description provided for @backupNowAction.
  ///
  /// In en, this message translates to:
  /// **'Backup Now'**
  String get backupNowAction;

  /// No description provided for @restoreFromDriveAction.
  ///
  /// In en, this message translates to:
  /// **'Restore from Drive'**
  String get restoreFromDriveAction;

  /// No description provided for @manageModulesAndBooks.
  ///
  /// In en, this message translates to:
  /// **'Ledger Books & Modules'**
  String get manageModulesAndBooks;

  /// No description provided for @manageMultiBook.
  ///
  /// In en, this message translates to:
  /// **'Ledger Books Management (Multi-Book)'**
  String get manageMultiBook;

  /// No description provided for @activeBookLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Active Ledger'**
  String get activeBookLabel;

  /// No description provided for @manageBankAccounts.
  ///
  /// In en, this message translates to:
  /// **'Bank Accounts & Cards'**
  String get manageBankAccounts;

  /// No description provided for @registeredAccounts.
  ///
  /// In en, this message translates to:
  /// **'registered accounts'**
  String get registeredAccounts;

  /// No description provided for @contactsAndDebts.
  ///
  /// In en, this message translates to:
  /// **'Contacts & Person Debts'**
  String get contactsAndDebts;

  /// No description provided for @savingsGoalsAndFunds.
  ///
  /// In en, this message translates to:
  /// **'Savings Goals & Sinking Funds'**
  String get savingsGoalsAndFunds;

  /// No description provided for @assetsGoldCrypto.
  ///
  /// In en, this message translates to:
  /// **'Assets, Gold & Crypto Portfolio'**
  String get assetsGoldCrypto;

  /// No description provided for @loansAndAprTitle.
  ///
  /// In en, this message translates to:
  /// **'Loans & True APR Calculator'**
  String get loansAndAprTitle;

  /// No description provided for @debtSnowballSimulator.
  ///
  /// In en, this message translates to:
  /// **'Debt Free Simulator (Snowball)'**
  String get debtSnowballSimulator;

  /// No description provided for @localAndOfflineBackup.
  ///
  /// In en, this message translates to:
  /// **'Local & Offline Backup'**
  String get localAndOfflineBackup;

  /// No description provided for @exportLocalJson.
  ///
  /// In en, this message translates to:
  /// **'Export Local Backup (JSON)'**
  String get exportLocalJson;

  /// No description provided for @exportLocalJsonDesc.
  ///
  /// In en, this message translates to:
  /// **'Encrypted export with SHA-256 copied to clipboard'**
  String get exportLocalJsonDesc;

  /// No description provided for @restoreLocalBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup File'**
  String get restoreLocalBackup;

  /// No description provided for @restoreLocalBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Verify data structure integrity & restore'**
  String get restoreLocalBackupDesc;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'HesabKetab - Version 1.0.0'**
  String get appVersionLabel;

  /// No description provided for @appFooterDesc.
  ///
  /// In en, this message translates to:
  /// **'Designed and developed with BMAD standards & Cloud Auto-Backup'**
  String get appFooterDesc;

  /// No description provided for @langChangedFa.
  ///
  /// In en, this message translates to:
  /// **'زبان برنامه به فارسی تغییر یافت'**
  String get langChangedFa;

  /// No description provided for @langChangedEn.
  ///
  /// In en, this message translates to:
  /// **'Application language set to English'**
  String get langChangedEn;

  /// No description provided for @toman.
  ///
  /// In en, this message translates to:
  /// **'Toman (IRT)'**
  String get toman;

  /// No description provided for @rial.
  ///
  /// In en, this message translates to:
  /// **'Rial (IRR)'**
  String get rial;

  /// No description provided for @dollar.
  ///
  /// In en, this message translates to:
  /// **'Dollar (\\\$USD)'**
  String get dollar;

  /// No description provided for @euro.
  ///
  /// In en, this message translates to:
  /// **'Euro (€)'**
  String get euro;

  /// No description provided for @loanNotifications.
  ///
  /// In en, this message translates to:
  /// **'Installment Reminders'**
  String get loanNotifications;

  /// No description provided for @enableLoanNotifications.
  ///
  /// In en, this message translates to:
  /// **'Due Date Notifications'**
  String get enableLoanNotifications;

  /// No description provided for @notificationLeadDays.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get notificationLeadDays;

  /// No description provided for @leadDaySameDay.
  ///
  /// In en, this message translates to:
  /// **'On Due Date'**
  String get leadDaySameDay;

  /// No description provided for @leadDay1.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get leadDay1;

  /// No description provided for @leadDay2.
  ///
  /// In en, this message translates to:
  /// **'2 days before'**
  String get leadDay2;

  /// No description provided for @leadDay3.
  ///
  /// In en, this message translates to:
  /// **'3 days before'**
  String get leadDay3;

  /// No description provided for @leadDay5.
  ///
  /// In en, this message translates to:
  /// **'5 days before'**
  String get leadDay5;

  /// No description provided for @leadDay7.
  ///
  /// In en, this message translates to:
  /// **'7 days before (1 week)'**
  String get leadDay7;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Google Drive Cloud Backup'**
  String get cloudBackup;

  /// No description provided for @googleDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get googleDriveTitle;

  /// No description provided for @googleDriveDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically backup encrypted data to your secure Google Drive'**
  String get googleDriveDesc;

  /// No description provided for @googleAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Google Account'**
  String get googleAccount;

  /// No description provided for @notLinked.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notLinked;

  /// No description provided for @linked.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get linked;

  /// No description provided for @connectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Account'**
  String get connectGoogle;

  /// No description provided for @disconnectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectGoogle;

  /// No description provided for @backupPath.
  ///
  /// In en, this message translates to:
  /// **'Storage Path: Google Drive > HesabKetab_Backups'**
  String get backupPath;

  /// No description provided for @autoBackupFreq.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup Frequency'**
  String get autoBackupFreq;

  /// No description provided for @freqOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get freqOff;

  /// No description provided for @freqDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freqDaily;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get freqWeekly;

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get freqMonthly;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Backup Now'**
  String get backupNow;

  /// No description provided for @restoreDrive.
  ///
  /// In en, this message translates to:
  /// **'Restore from Drive'**
  String get restoreDrive;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last Backup'**
  String get lastBackup;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @googleDriveDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected from Google Drive'**
  String get googleDriveDisconnected;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get enterValidEmail;

  /// No description provided for @saveAndConnect.
  ///
  /// In en, this message translates to:
  /// **'Save & Connect'**
  String get saveAndConnect;

  /// No description provided for @restoreFromGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Restore Data from Google Drive'**
  String get restoreFromGoogleDrive;

  /// No description provided for @restoreConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'Restoring will overwrite current local data with the cloud backup.'**
  String get restoreConfirmDesc;

  /// No description provided for @confirmAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Restore'**
  String get confirmAndRestore;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully from Google Drive.'**
  String get restoreSuccess;

  /// No description provided for @restoreNotFound.
  ///
  /// In en, this message translates to:
  /// **'No backup found in Google Drive or data is invalid.'**
  String get restoreNotFound;

  /// No description provided for @pickBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Pick File from Google Drive / Storage'**
  String get pickBackupFile;

  /// No description provided for @restoreLatestSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Restore from Latest Saved Snapshot'**
  String get restoreLatestSnapshot;

  /// No description provided for @backupArchiveHistory.
  ///
  /// In en, this message translates to:
  /// **'Backup Archive History'**
  String get backupArchiveHistory;

  /// No description provided for @integrityVerified.
  ///
  /// In en, this message translates to:
  /// **'Data Integrity Verified (SHA-256)'**
  String get integrityVerified;

  /// No description provided for @backupFilePreview.
  ///
  /// In en, this message translates to:
  /// **'Backup Content Preview'**
  String get backupFilePreview;

  /// No description provided for @noBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No backups recorded yet'**
  String get noBackupsFound;

  /// No description provided for @accountsCountFull.
  ///
  /// In en, this message translates to:
  /// **'Bank Accounts & Funds'**
  String get accountsCountFull;

  /// No description provided for @backupEncryptedDesc.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup archive created successfully.'**
  String get backupEncryptedDesc;

  /// No description provided for @copyBackupCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Backup Code'**
  String get copyBackupCode;

  /// No description provided for @backupCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Backup code copied to clipboard'**
  String get backupCodeCopied;

  /// No description provided for @restoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup Code'**
  String get restoreFromFile;

  /// No description provided for @pasteBackupCode.
  ///
  /// In en, this message translates to:
  /// **'Paste backup text code here:'**
  String get pasteBackupCode;

  /// No description provided for @restoreLocalSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully'**
  String get restoreLocalSuccess;

  /// No description provided for @invalidBackupCode.
  ///
  /// In en, this message translates to:
  /// **'Error: Invalid or corrupted backup code'**
  String get invalidBackupCode;

  /// No description provided for @restoreDataAction.
  ///
  /// In en, this message translates to:
  /// **'Restore Data'**
  String get restoreDataAction;

  /// No description provided for @amortizationSchedule.
  ///
  /// In en, this message translates to:
  /// **'Amortization Schedule'**
  String get amortizationSchedule;

  /// No description provided for @installmentNumber.
  ///
  /// In en, this message translates to:
  /// **'Installment #'**
  String get installmentNumber;

  /// No description provided for @installmentDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get installmentDate;

  /// No description provided for @installmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get installmentAmount;

  /// No description provided for @principalShare.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get principalShare;

  /// No description provided for @interestShare.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interestShare;

  /// No description provided for @remainingBalance.
  ///
  /// In en, this message translates to:
  /// **'Remaining Balance'**
  String get remainingBalance;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusCurrent.
  ///
  /// In en, this message translates to:
  /// **'Due Now'**
  String get statusCurrent;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @totalLoanAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Loan Principal'**
  String get totalLoanAmount;

  /// No description provided for @totalLoanInterest.
  ///
  /// In en, this message translates to:
  /// **'Total Interest'**
  String get totalLoanInterest;

  /// No description provided for @totalRepayment.
  ///
  /// In en, this message translates to:
  /// **'Total Repayment'**
  String get totalRepayment;

  /// No description provided for @loanProgress.
  ///
  /// In en, this message translates to:
  /// **'Payoff Progress'**
  String get loanProgress;

  /// No description provided for @addNewLoan.
  ///
  /// In en, this message translates to:
  /// **'Add New Loan'**
  String get addNewLoan;

  /// No description provided for @loanName.
  ///
  /// In en, this message translates to:
  /// **'Loan Name'**
  String get loanName;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Annual Interest Rate'**
  String get interestRate;

  /// No description provided for @durationMonths.
  ///
  /// In en, this message translates to:
  /// **'Duration (Months)'**
  String get durationMonths;

  /// No description provided for @payInstallment.
  ///
  /// In en, this message translates to:
  /// **'Pay Installment'**
  String get payInstallment;

  /// No description provided for @installmentPaidSuccess.
  ///
  /// In en, this message translates to:
  /// **'Installment paid and deducted from account'**
  String get installmentPaidSuccess;

  /// No description provided for @transactionsAndCalendar.
  ///
  /// In en, this message translates to:
  /// **'Transactions & Calendar'**
  String get transactionsAndCalendar;

  /// No description provided for @continuousListView.
  ///
  /// In en, this message translates to:
  /// **'Continuous List View'**
  String get continuousListView;

  /// No description provided for @solarCalendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar View'**
  String get solarCalendarView;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search title, account, or amount...'**
  String get searchPlaceholder;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @allExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get allExpenses;

  /// No description provided for @allIncomes.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get allIncomes;

  /// No description provided for @allTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get allTransfers;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get transactionDetails;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// No description provided for @deleteTransactionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction?'**
  String get deleteTransactionConfirm;

  /// No description provided for @noTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No transactions match your criteria'**
  String get noTransactionsFound;

  /// No description provided for @transactionDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted successfully'**
  String get transactionDeletedSuccess;

  /// No description provided for @transactionsOfDay.
  ///
  /// In en, this message translates to:
  /// **'Transactions on'**
  String get transactionsOfDay;

  /// No description provided for @removeDayFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear day filter'**
  String get removeDayFilter;

  /// No description provided for @transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'Total Transactions'**
  String get transactionsCount;

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous Month'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next Month'**
  String get nextMonth;

  /// No description provided for @newAccountSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Open & Register New Account'**
  String get newAccountSheetTitle;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Title (e.g. Bank Card, Cash Wallet)'**
  String get accountNameLabel;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountTypeLabel;

  /// No description provided for @typeBankCard.
  ///
  /// In en, this message translates to:
  /// **'Bank Card / Account'**
  String get typeBankCard;

  /// No description provided for @typeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash / Banknotes'**
  String get typeCash;

  /// No description provided for @typeWallet.
  ///
  /// In en, this message translates to:
  /// **'Digital Wallet'**
  String get typeWallet;

  /// No description provided for @typeGold.
  ///
  /// In en, this message translates to:
  /// **'Gold & Vault Reserve'**
  String get typeGold;

  /// No description provided for @typeCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto Wallet'**
  String get typeCrypto;

  /// No description provided for @typeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings Account'**
  String get typeSavings;

  /// No description provided for @initialBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get initialBalanceLabel;

  /// No description provided for @bankNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Bank Name (Optional)'**
  String get bankNameOptional;

  /// No description provided for @cardNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Card Number or Last 4 Digits (Optional)'**
  String get cardNumberOptional;

  /// No description provided for @accountColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Color Accent:'**
  String get accountColorLabel;

  /// No description provided for @includeInTotalDesc.
  ///
  /// In en, this message translates to:
  /// **'If disabled, excluded from total liquid calculations'**
  String get includeInTotalDesc;

  /// No description provided for @saveAndCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Save & Create Account'**
  String get saveAndCreateAccount;

  /// No description provided for @enterAccountNamePrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter an account title'**
  String get enterAccountNamePrompt;

  /// No description provided for @accountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'New account created and saved successfully'**
  String get accountCreatedSuccess;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @threeMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 3 Months'**
  String get threeMonths;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @spendingForecast.
  ///
  /// In en, this message translates to:
  /// **'Month-End Spending Forecast'**
  String get spendingForecast;

  /// No description provided for @dailyBurnRate.
  ///
  /// In en, this message translates to:
  /// **'Daily Variable Burn Rate'**
  String get dailyBurnRate;

  /// No description provided for @fixedCommitments.
  ///
  /// In en, this message translates to:
  /// **'Fixed Commitments & Installments'**
  String get fixedCommitments;

  /// No description provided for @estimatedTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Estimated Total Expenses'**
  String get estimatedTotalExpense;

  /// No description provided for @categoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get categoryBreakdown;

  /// No description provided for @incomeVsExpense.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expenses'**
  String get incomeVsExpense;

  /// No description provided for @savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get savingsRate;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @debtPlanner.
  ///
  /// In en, this message translates to:
  /// **'Debt Payoff Planner'**
  String get debtPlanner;

  /// No description provided for @snowballStrategy.
  ///
  /// In en, this message translates to:
  /// **'Snowball Method'**
  String get snowballStrategy;

  /// No description provided for @avalancheStrategy.
  ///
  /// In en, this message translates to:
  /// **'Avalanche Method'**
  String get avalancheStrategy;

  /// No description provided for @extraBudget.
  ///
  /// In en, this message translates to:
  /// **'Extra Monthly Payoff Budget'**
  String get extraBudget;

  /// No description provided for @monthsToPayoff.
  ///
  /// In en, this message translates to:
  /// **'Payoff Timeline'**
  String get monthsToPayoff;

  /// No description provided for @totalDebts.
  ///
  /// In en, this message translates to:
  /// **'Total Debts'**
  String get totalDebts;

  /// No description provided for @totalReceivables.
  ///
  /// In en, this message translates to:
  /// **'Total Receivables'**
  String get totalReceivables;

  /// No description provided for @addNewAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Account or Card'**
  String get addNewAccountTitle;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountName;

  /// No description provided for @initialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get initialBalance;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountType;

  /// No description provided for @bankCard.
  ///
  /// In en, this message translates to:
  /// **'Bank Card'**
  String get bankCard;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get investment;

  /// No description provided for @addNewTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Record New Transaction'**
  String get addNewTransactionTitle;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get selectAccount;

  /// No description provided for @addNewContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact & Debt'**
  String get addNewContact;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Contact Name'**
  String get contactName;

  /// No description provided for @debtType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get debtType;

  /// No description provided for @iOwe.
  ///
  /// In en, this message translates to:
  /// **'I Owe (Borrowed)'**
  String get iOwe;

  /// No description provided for @theyOwe.
  ///
  /// In en, this message translates to:
  /// **'They Owe (Lent)'**
  String get theyOwe;

  /// No description provided for @addNewAsset.
  ///
  /// In en, this message translates to:
  /// **'Add Capital Asset'**
  String get addNewAsset;

  /// No description provided for @assetName.
  ///
  /// In en, this message translates to:
  /// **'Asset Name'**
  String get assetName;

  /// No description provided for @assetValue.
  ///
  /// In en, this message translates to:
  /// **'Current Estimated Value'**
  String get assetValue;

  /// No description provided for @gold.
  ///
  /// In en, this message translates to:
  /// **'Gold & Coins'**
  String get gold;

  /// No description provided for @crypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get crypto;

  /// No description provided for @realEstate.
  ///
  /// In en, this message translates to:
  /// **'Real Estate & Vehicles'**
  String get realEstate;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New Savings Goal'**
  String get newGoal;

  /// No description provided for @targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target Amount'**
  String get targetAmount;

  /// No description provided for @enterSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Please enter security PIN'**
  String get enterSecurityPin;

  /// No description provided for @pinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN code'**
  String get pinIncorrect;

  /// No description provided for @unlockWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Biometrics'**
  String get unlockWithBiometrics;

  /// No description provided for @biometricPrompt.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to access HesabKetab'**
  String get biometricPrompt;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'100% Offline & Private Security'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'All your financial data and transactions are securely stored exclusively on your device with zero data sent to external servers.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Precise & Comprehensive Solar Calendar'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Accurate 33-year leap cycle calculations, transaction categorization, and flawless monthly reports.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Smart Debt Payoff Simulator'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Plan loan and debt settlements using Snowball and Avalanche methods by rolling over freed-up payments.'**
  String get onboardingDesc3;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @startHesabKetab.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get startHesabKetab;

  /// No description provided for @defaultCurrencyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Default Currency:'**
  String get defaultCurrencyPrompt;

  /// No description provided for @tomanDefault.
  ///
  /// In en, this message translates to:
  /// **'Toman (Default)'**
  String get tomanDefault;

  /// No description provided for @rialIran.
  ///
  /// In en, this message translates to:
  /// **'Iranian Rial'**
  String get rialIran;

  /// No description provided for @dollarUs.
  ///
  /// In en, this message translates to:
  /// **'US Dollar (\\\$)'**
  String get dollarUs;

  /// No description provided for @euroEu.
  ///
  /// In en, this message translates to:
  /// **'Euro (€)'**
  String get euroEu;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'HesabKetab'**
  String get appTitle;

  /// No description provided for @appSlogan.
  ///
  /// In en, this message translates to:
  /// **'Smart, Accurate & Secure Financial Management'**
  String get appSlogan;

  /// No description provided for @appOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Offline & Private • Serverless Architecture'**
  String get appOfflineBadge;

  /// No description provided for @booksManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Ledgers'**
  String get booksManagementTitle;

  /// No description provided for @createBookDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Ledger'**
  String get createBookDialogTitle;

  /// No description provided for @bookNameDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Ledger Name'**
  String get bookNameDialogLabel;

  /// No description provided for @bookNameDialogHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Workshop, Trip, Family'**
  String get bookNameDialogHint;

  /// No description provided for @createBookAction.
  ///
  /// In en, this message translates to:
  /// **'Create Ledger'**
  String get createBookAction;

  /// No description provided for @multiBookBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'100% Independent Multi-Ledgers'**
  String get multiBookBannerTitle;

  /// No description provided for @multiBookBannerDesc.
  ///
  /// In en, this message translates to:
  /// **'Accounts, balances, loans, and transactions of each ledger are strictly isolated and calculated separately.'**
  String get multiBookBannerDesc;

  /// No description provided for @activeBookStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Active Ledger'**
  String get activeBookStatus;

  /// No description provided for @secondaryBookStatus.
  ///
  /// In en, this message translates to:
  /// **'Secondary Ledger'**
  String get secondaryBookStatus;

  /// No description provided for @activeBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadge;

  /// No description provided for @bookAggregateBalance.
  ///
  /// In en, this message translates to:
  /// **'Ledger Total Balance:'**
  String get bookAggregateBalance;

  /// No description provided for @connectedAccountsSuffix.
  ///
  /// In en, this message translates to:
  /// **'accounts connected'**
  String get connectedAccountsSuffix;

  /// No description provided for @transactionsCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'transactions'**
  String get transactionsCountSuffix;

  /// No description provided for @switchToBookAction.
  ///
  /// In en, this message translates to:
  /// **'Switch to This Ledger'**
  String get switchToBookAction;

  /// No description provided for @addNewBookAction.
  ///
  /// In en, this message translates to:
  /// **'Add New Ledger'**
  String get addNewBookAction;

  /// Toast shown when active ledger is switched
  ///
  /// In en, this message translates to:
  /// **'Ledger switched to \"{name}\".'**
  String bookSwitchedToast(String name);

  /// No description provided for @loansAndAprScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Loans & Real APR Calculator'**
  String get loansAndAprScreenTitle;

  /// No description provided for @addNewLoanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add New Loan'**
  String get addNewLoanTooltip;

  /// No description provided for @newLoanDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Register New Facility / Loan'**
  String get newLoanDialogTitle;

  /// No description provided for @editLoanDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Loan Details'**
  String get editLoanDialogTitle;

  /// No description provided for @loanTitleInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan Title (e.g., Mortgage)'**
  String get loanTitleInputLabel;

  /// No description provided for @principalAmountInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Principal Amount'**
  String get principalAmountInputLabel;

  /// No description provided for @monthlyInstallmentInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Installment Amount'**
  String get monthlyInstallmentInputLabel;

  /// No description provided for @totalInstallmentsInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Installments (Months)'**
  String get totalInstallmentsInputLabel;

  /// No description provided for @lenderNameInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank / Lending Institution'**
  String get lenderNameInputLabel;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'First Installment Date:'**
  String get startDateLabel;

  /// No description provided for @dueDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Due Day:'**
  String get dueDayLabel;

  /// No description provided for @monthSuffix.
  ///
  /// In en, this message translates to:
  /// **'mo'**
  String get monthSuffix;

  /// No description provided for @approximateEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated Payoff Date:'**
  String get approximateEndDateLabel;

  /// No description provided for @linkedDeductionAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Deduction Account'**
  String get linkedDeductionAccount;

  /// No description provided for @submitLoanAction.
  ///
  /// In en, this message translates to:
  /// **'Save Loan'**
  String get submitLoanAction;

  /// No description provided for @deleteLoanDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Loan'**
  String get deleteLoanDialogTitle;

  /// No description provided for @deleteLoanDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this loan information?'**
  String get deleteLoanDialogConfirm;

  /// No description provided for @payInstallmentModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay Loan Installment:'**
  String get payInstallmentModalTitle;

  /// No description provided for @installmentAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Installment Amount to Pay:'**
  String get installmentAmountLabel;

  /// No description provided for @deductFromAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Deduct from which account / card?'**
  String get deductFromAccountPrompt;

  /// No description provided for @noAccountDeductWarning.
  ///
  /// In en, this message translates to:
  /// **'No accounts registered; installment will be logged without balance deduction.'**
  String get noAccountDeductWarning;

  /// No description provided for @installmentPaidToast.
  ///
  /// In en, this message translates to:
  /// **'Installment recorded and deducted successfully.'**
  String get installmentPaidToast;

  /// No description provided for @confirmAndPayInstallment.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Pay Installment'**
  String get confirmAndPayInstallment;

  /// No description provided for @impliedAprCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Implied Real APR Calculator'**
  String get impliedAprCardTitle;

  /// No description provided for @loanPrincipalPLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan Principal (P)'**
  String get loanPrincipalPLabel;

  /// No description provided for @installmentALabel.
  ///
  /// In en, this message translates to:
  /// **'Installment Amount (A)'**
  String get installmentALabel;

  /// No description provided for @durationNLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration in Months (n)'**
  String get durationNLabel;

  /// No description provided for @calculatedAprLabel.
  ///
  /// In en, this message translates to:
  /// **'Real Annual Interest Rate (APR):'**
  String get calculatedAprLabel;

  /// No description provided for @totalSurplusCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Extra Interest & Fees:'**
  String get totalSurplusCostLabel;

  /// No description provided for @activeLoansSection.
  ///
  /// In en, this message translates to:
  /// **'Active Facilities & Loans'**
  String get activeLoansSection;

  /// No description provided for @newLoanButton.
  ///
  /// In en, this message translates to:
  /// **'New Loan'**
  String get newLoanButton;

  /// No description provided for @noLoansInBook.
  ///
  /// In en, this message translates to:
  /// **'No loans registered in this ledger yet'**
  String get noLoansInBook;

  /// No description provided for @registerFirstLoan.
  ///
  /// In en, this message translates to:
  /// **'Register First Loan'**
  String get registerFirstLoan;

  /// No description provided for @lenderPrefix.
  ///
  /// In en, this message translates to:
  /// **'Lender:'**
  String get lenderPrefix;

  /// No description provided for @editLoanAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Loan'**
  String get editLoanAction;

  /// No description provided for @deleteLoanAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Loan'**
  String get deleteLoanAction;

  /// No description provided for @startDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'Start:'**
  String get startDatePrefix;

  /// No description provided for @endDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'End:'**
  String get endDatePrefix;

  /// No description provided for @nextDueDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'Next Due:'**
  String get nextDueDatePrefix;

  /// No description provided for @installmentsOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get installmentsOf;

  /// No description provided for @installmentsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Installments:'**
  String get installmentsCountLabel;

  /// No description provided for @eachInstallmentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Per Installment:'**
  String get eachInstallmentPrefix;

  /// No description provided for @scheduleTableButton.
  ///
  /// In en, this message translates to:
  /// **'Amortization Table'**
  String get scheduleTableButton;

  /// No description provided for @principalShort.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get principalShort;

  /// No description provided for @interestShort.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interestShort;

  /// No description provided for @remainingShort.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remainingShort;

  /// No description provided for @transactionDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Transaction Date'**
  String get transactionDateTitle;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// No description provided for @selectFromCalendar.
  ///
  /// In en, this message translates to:
  /// **'Select from Jalali / Gregorian Calendar'**
  String get selectFromCalendar;

  /// No description provided for @validAmountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get validAmountPrompt;

  /// No description provided for @selectAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please select an account'**
  String get selectAccountPrompt;

  /// No description provided for @selectDestAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please select destination account'**
  String get selectDestAccountPrompt;

  /// No description provided for @sameAccountError.
  ///
  /// In en, this message translates to:
  /// **'Source and destination accounts cannot be identical'**
  String get sameAccountError;

  /// No description provided for @noActiveAccountInBook.
  ///
  /// In en, this message translates to:
  /// **'No active account found in this ledger. Please create an account first.'**
  String get noActiveAccountInBook;

  /// No description provided for @sourceAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'From Source Account'**
  String get sourceAccountLabel;

  /// No description provided for @destAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'To Destination Account'**
  String get destAccountLabel;

  /// No description provided for @relatedAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Related Account'**
  String get relatedAccountLabel;

  /// No description provided for @contactPersonLabel.
  ///
  /// In en, this message translates to:
  /// **'Counterparty / Contact'**
  String get contactPersonLabel;

  /// No description provided for @expenseCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories:'**
  String get expenseCategoriesLabel;

  /// No description provided for @incomeCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Income Categories:'**
  String get incomeCategoriesLabel;

  /// No description provided for @transactionNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Description / Note (Optional)'**
  String get transactionNotePlaceholder;

  /// No description provided for @saveExpenseAction.
  ///
  /// In en, this message translates to:
  /// **'Record Expense'**
  String get saveExpenseAction;

  /// No description provided for @saveIncomeAction.
  ///
  /// In en, this message translates to:
  /// **'Record Income'**
  String get saveIncomeAction;

  /// No description provided for @saveTransferAction.
  ///
  /// In en, this message translates to:
  /// **'Record Transfer'**
  String get saveTransferAction;

  /// No description provided for @saveDebtAction.
  ///
  /// In en, this message translates to:
  /// **'Record Debt Repayment'**
  String get saveDebtAction;

  /// No description provided for @assetTitlePrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter asset title'**
  String get assetTitlePrompt;

  /// No description provided for @assetQtyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter quantity/amount'**
  String get assetQtyPrompt;

  /// No description provided for @addAssetSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Asset, Gold or Currency'**
  String get addAssetSheetTitle;

  /// No description provided for @editAssetSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Asset & Market Value'**
  String get editAssetSheetTitle;

  /// No description provided for @assetTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset Title (e.g., 18K Gold, Coin, Apartment)'**
  String get assetTitleLabel;

  /// No description provided for @assetTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset Type'**
  String get assetTypeLabel;

  /// No description provided for @assetTypeGold.
  ///
  /// In en, this message translates to:
  /// **'Gold & Coins'**
  String get assetTypeGold;

  /// No description provided for @assetTypeRealEstate.
  ///
  /// In en, this message translates to:
  /// **'Real Estate & Land'**
  String get assetTypeRealEstate;

  /// No description provided for @assetTypeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles & Automotive'**
  String get assetTypeVehicle;

  /// No description provided for @assetTypeCurrency.
  ///
  /// In en, this message translates to:
  /// **'Foreign Currency & Cash'**
  String get assetTypeCurrency;

  /// No description provided for @assetTypeStock.
  ///
  /// In en, this message translates to:
  /// **'Stocks & Securities'**
  String get assetTypeStock;

  /// No description provided for @assetTypeCrypto.
  ///
  /// In en, this message translates to:
  /// **'Cryptocurrency'**
  String get assetTypeCrypto;

  /// No description provided for @assetQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity / Count / Area'**
  String get assetQtyLabel;

  /// No description provided for @assetCurrentUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Current Market Unit Price'**
  String get assetCurrentUnitPrice;

  /// No description provided for @assetPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase Unit Price (Optional)'**
  String get assetPurchasePrice;

  /// No description provided for @saveAssetAction.
  ///
  /// In en, this message translates to:
  /// **'Save Asset to Portfolio'**
  String get saveAssetAction;

  /// No description provided for @editAssetAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Asset'**
  String get editAssetAction;

  /// No description provided for @deleteAssetAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Asset'**
  String get deleteAssetAction;

  /// No description provided for @contactNamePrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter contact name'**
  String get contactNamePrompt;

  /// No description provided for @addContactDebtSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Contact & Debt / Receivable'**
  String get addContactDebtSheetTitle;

  /// No description provided for @editContactDebtSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Contact & Debt / Receivable'**
  String get editContactDebtSheetTitle;

  /// No description provided for @contactFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Full Name'**
  String get contactFullNameLabel;

  /// No description provided for @contactPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get contactPhoneOptional;

  /// No description provided for @initialAccountStatus.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance Status:'**
  String get initialAccountStatus;

  /// No description provided for @theyOweMeRadio.
  ///
  /// In en, this message translates to:
  /// **'They owe me (Receivable)'**
  String get theyOweMeRadio;

  /// No description provided for @iOweThemRadio.
  ///
  /// In en, this message translates to:
  /// **'I owe them (Payable)'**
  String get iOweThemRadio;

  /// No description provided for @initialDebtAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial Debt / Receivable Amount'**
  String get initialDebtAmountLabel;

  /// No description provided for @contactNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note or memo (Optional)'**
  String get contactNoteOptional;

  /// No description provided for @saveContactAction.
  ///
  /// In en, this message translates to:
  /// **'Save to Ledgers'**
  String get saveContactAction;

  /// No description provided for @editContactAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Contact'**
  String get editContactAction;

  /// No description provided for @deleteContactAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get deleteContactAction;

  /// No description provided for @settleDebtAction.
  ///
  /// In en, this message translates to:
  /// **'Settle Balance to Zero'**
  String get settleDebtAction;

  /// No description provided for @goalTitlePrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter savings goal title'**
  String get goalTitlePrompt;

  /// No description provided for @goalAmountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid goal amount'**
  String get goalAmountPrompt;

  /// No description provided for @newGoalSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Define New Savings Goal'**
  String get newGoalSheetTitle;

  /// No description provided for @editGoalSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Savings Goal'**
  String get editGoalSheetTitle;

  /// No description provided for @goalTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal Title (e.g., Car purchase, Trip, Emergency fund)'**
  String get goalTitleLabel;

  /// No description provided for @finalTargetAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Amount'**
  String get finalTargetAmountLabel;

  /// No description provided for @collectedAmountSoFar.
  ///
  /// In en, this message translates to:
  /// **'Amount Collected So Far'**
  String get collectedAmountSoFar;

  /// No description provided for @chooseGoalIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose Goal Icon:'**
  String get chooseGoalIcon;

  /// No description provided for @createSavingsGoalAction.
  ///
  /// In en, this message translates to:
  /// **'Create Savings Goal'**
  String get createSavingsGoalAction;

  /// No description provided for @editGoalAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Savings Goal'**
  String get editGoalAction;

  /// No description provided for @deleteGoalAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Goal'**
  String get deleteGoalAction;

  /// No description provided for @depositToGoalAction.
  ///
  /// In en, this message translates to:
  /// **'Deposit / Add to Goal'**
  String get depositToGoalAction;

  /// No description provided for @debtPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt Payoff Simulator'**
  String get debtPlannerTitle;

  /// No description provided for @debtSnowballMethod.
  ///
  /// In en, this message translates to:
  /// **'Snowball Method'**
  String get debtSnowballMethod;

  /// No description provided for @smallestBalanceFirst.
  ///
  /// In en, this message translates to:
  /// **'Lowest balance first'**
  String get smallestBalanceFirst;

  /// No description provided for @debtAvalancheMethod.
  ///
  /// In en, this message translates to:
  /// **'Avalanche Method'**
  String get debtAvalancheMethod;

  /// No description provided for @highestAprFirst.
  ///
  /// In en, this message translates to:
  /// **'Highest interest first'**
  String get highestAprFirst;

  /// No description provided for @payoffSimulationHeader.
  ///
  /// In en, this message translates to:
  /// **'Payoff Simulation Summary'**
  String get payoffSimulationHeader;

  /// No description provided for @acceleratedTimeline.
  ///
  /// In en, this message translates to:
  /// **'Accelerated Payoff Plan'**
  String get acceleratedTimeline;

  /// No description provided for @totalDebtBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Outstanding Debt:'**
  String get totalDebtBalance;

  /// No description provided for @monthsToDebtFree.
  ///
  /// In en, this message translates to:
  /// **'Time to Debt-Free:'**
  String get monthsToDebtFree;

  /// No description provided for @totalInterestCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Total Interest Cost:'**
  String get totalInterestCostTitle;

  /// No description provided for @extraMonthlyPaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Extra Payment'**
  String get extraMonthlyPaymentLabel;

  /// No description provided for @acceleratedTimelineDesc.
  ///
  /// In en, this message translates to:
  /// **'With extra payment and rolling over completed installments:'**
  String get acceleratedTimelineDesc;

  /// No description provided for @debtToPersonPrefix.
  ///
  /// In en, this message translates to:
  /// **'Debt to'**
  String get debtToPersonPrefix;

  /// No description provided for @loanPrefix.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loanPrefix;

  /// No description provided for @minPaymentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Min Payment:'**
  String get minPaymentPrefix;

  /// No description provided for @remainingBalancePrefix.
  ///
  /// In en, this message translates to:
  /// **'Remaining:'**
  String get remainingBalancePrefix;

  /// No description provided for @financialReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Reports & Analytics'**
  String get financialReportsTitle;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get periodThisMonth;

  /// No description provided for @periodThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 3 Months'**
  String get periodThreeMonths;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get periodThisYear;

  /// No description provided for @totalIncomeStat.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncomeStat;

  /// No description provided for @totalExpenseStat.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenseStat;

  /// No description provided for @netSavingsStat.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get netSavingsStat;

  /// No description provided for @savingsRateStat.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get savingsRateStat;

  /// No description provided for @categoryExpenseShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Breakdown by Category'**
  String get categoryExpenseShareTitle;

  /// No description provided for @miscCategory.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get miscCategory;

  /// No description provided for @noTransactionsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No transactions recorded in this period'**
  String get noTransactionsInPeriod;

  /// No description provided for @totalExpenseChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenseChartLabel;

  /// No description provided for @monthlyIncomeExpenseComparison.
  ///
  /// In en, this message translates to:
  /// **'Current Month Income vs Expense'**
  String get monthlyIncomeExpenseComparison;

  /// No description provided for @totalIncomeChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncomeChartLabel;

  /// No description provided for @totalExpenseBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenseBarLabel;

  /// No description provided for @cat_food.
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get cat_food;

  /// No description provided for @cat_transport.
  ///
  /// In en, this message translates to:
  /// **'Transportation & Fuel'**
  String get cat_transport;

  /// No description provided for @cat_housing.
  ///
  /// In en, this message translates to:
  /// **'Housing & Utilities'**
  String get cat_housing;

  /// No description provided for @cat_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping & Clothing'**
  String get cat_shopping;

  /// No description provided for @cat_health.
  ///
  /// In en, this message translates to:
  /// **'Health & Medical'**
  String get cat_health;

  /// No description provided for @cat_entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment & Leisure'**
  String get cat_entertainment;

  /// No description provided for @cat_education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get cat_education;

  /// No description provided for @cat_salary.
  ///
  /// In en, this message translates to:
  /// **'Salary & Wages'**
  String get cat_salary;

  /// No description provided for @cat_investment.
  ///
  /// In en, this message translates to:
  /// **'Investment Income'**
  String get cat_investment;

  /// No description provided for @cat_bonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus & Gifts'**
  String get cat_bonus;

  /// No description provided for @cat_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cat_other;

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly Budget'**
  String get monthlyBudget;

  /// No description provided for @setMonthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Set Monthly Budget'**
  String get setMonthlyBudget;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Budget Limit'**
  String get budgetLimit;

  /// No description provided for @budgetSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetSpent;

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining Budget'**
  String get budgetRemaining;

  /// No description provided for @budgetExceeded.
  ///
  /// In en, this message translates to:
  /// **'Over Budget'**
  String get budgetExceeded;

  /// No description provided for @budgetRollover.
  ///
  /// In en, this message translates to:
  /// **'Budget Rollover'**
  String get budgetRollover;

  /// No description provided for @budgetRolloverDesc.
  ///
  /// In en, this message translates to:
  /// **'Carry forward unspent budget to the next month'**
  String get budgetRolloverDesc;

  /// No description provided for @setBudgetCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Set a spending ceiling to track your monthly progress'**
  String get setBudgetCardDesc;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get editBudget;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get manageCategories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryName;

  /// No description provided for @categoryType.
  ///
  /// In en, this message translates to:
  /// **'Category Type'**
  String get categoryType;

  /// No description provided for @expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories'**
  String get expenseCategories;

  /// No description provided for @incomeCategories.
  ///
  /// In en, this message translates to:
  /// **'Income Categories'**
  String get incomeCategories;

  /// No description provided for @categoryBudget.
  ///
  /// In en, this message translates to:
  /// **'Category Monthly Budget'**
  String get categoryBudget;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get addContact;

  /// No description provided for @owesMe.
  ///
  /// In en, this message translates to:
  /// **'Owes me'**
  String get owesMe;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @valuableAssets.
  ///
  /// In en, this message translates to:
  /// **'Valuable Assets (Gold, FX, Property)'**
  String get valuableAssets;

  /// No description provided for @addAsset.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get addAsset;

  /// No description provided for @financialGoals.
  ///
  /// In en, this message translates to:
  /// **'Financial & Savings Goals'**
  String get financialGoals;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add Goal'**
  String get addGoal;

  /// No description provided for @savedAmount.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedAmount;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @resetAllData.
  ///
  /// In en, this message translates to:
  /// **'Reset All App Data'**
  String get resetAllData;

  /// No description provided for @resetDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get resetDataConfirmTitle;

  /// No description provided for @resetDataConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'This will erase all accounts, transactions, categories, and settings, resetting the app to factory defaults. This action cannot be undone.'**
  String get resetDataConfirmDesc;

  /// No description provided for @connectGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Drive'**
  String get connectGoogleDrive;

  /// No description provided for @googleEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Google Email (Gmail)'**
  String get googleEmailLabel;

  /// No description provided for @googleTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Direct OAuth Token (Optional)'**
  String get googleTokenLabel;

  /// No description provided for @googleTokenHint.
  ///
  /// In en, this message translates to:
  /// **'For direct REST API upload'**
  String get googleTokenHint;

  /// No description provided for @googleConnectedToast.
  ///
  /// In en, this message translates to:
  /// **'Google account {email} connected successfully'**
  String googleConnectedToast(String email);

  /// No description provided for @latestBackupFilePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Latest created backup file'**
  String get latestBackupFilePlaceholder;

  /// No description provided for @fileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'File name:'**
  String get fileNameLabel;

  /// No description provided for @backupContentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Contents of backup file:'**
  String get backupContentsLabel;

  /// No description provided for @includedInBalance.
  ///
  /// In en, this message translates to:
  /// **'Included in balance'**
  String get includedInBalance;

  /// No description provided for @excludedFromBalance.
  ///
  /// In en, this message translates to:
  /// **'Excluded from balance'**
  String get excludedFromBalance;

  /// No description provided for @reminderSetToast.
  ///
  /// In en, this message translates to:
  /// **'Reminder time set to {days} days before due date'**
  String reminderSetToast(Object days);

  /// No description provided for @backupSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to Google Drive successfully.'**
  String get backupSavedToast;

  /// No description provided for @backupErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Error sending backup'**
  String get backupErrorToast;

  /// No description provided for @eraseAllDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Erase all data and reset to factory defaults'**
  String get eraseAllDataDesc;

  /// No description provided for @allDataResetToast.
  ///
  /// In en, this message translates to:
  /// **'All app data reset successfully.'**
  String get allDataResetToast;

  /// No description provided for @deleteAccountConfirmWithName.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete account \"{name}\"?'**
  String deleteAccountConfirmWithName(String name);

  /// No description provided for @settledZeroBalance.
  ///
  /// In en, this message translates to:
  /// **'Settled (Zero balance)'**
  String get settledZeroBalance;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone:'**
  String get phoneLabel;

  /// No description provided for @settlePersonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Settle balance of \"{name}\" to zero?'**
  String settlePersonConfirm(String name);

  /// No description provided for @deletePersonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete contact \"{name}\"?'**
  String deletePersonConfirm(String name);

  /// No description provided for @deleteAssetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete asset \"{title}\"?'**
  String deleteAssetConfirm(String title);

  /// No description provided for @deleteGoalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete goal \"{title}\"?'**
  String deleteGoalConfirm(String title);

  /// No description provided for @deleteCategoryConfirmWithName.
  ///
  /// In en, this message translates to:
  /// **'Delete category \"{name}\"?'**
  String deleteCategoryConfirmWithName(String name);

  /// No description provided for @subCategoryOf.
  ///
  /// In en, this message translates to:
  /// **'Sub of \"{name}\"'**
  String subCategoryOf(String name);

  /// No description provided for @goalPrefix.
  ///
  /// In en, this message translates to:
  /// **'Goal:'**
  String get goalPrefix;

  /// No description provided for @withoutAccountDeduction.
  ///
  /// In en, this message translates to:
  /// **'Without account deduction'**
  String get withoutAccountDeduction;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle Theme'**
  String get toggleTheme;

  /// No description provided for @biometricAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication failed. Please use PIN.'**
  String get biometricAuthFailed;

  /// No description provided for @securityShield.
  ///
  /// In en, this message translates to:
  /// **'HesabKetab Security Shield'**
  String get securityShield;

  /// No description provided for @enter4Digits.
  ///
  /// In en, this message translates to:
  /// **'Enter 4 digits'**
  String get enter4Digits;

  /// No description provided for @digitsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} digits remaining'**
  String digitsRemaining(Object count);

  /// No description provided for @creditorLabel.
  ///
  /// In en, this message translates to:
  /// **'Creditor'**
  String get creditorLabel;

  /// No description provided for @debtorLabel.
  ///
  /// In en, this message translates to:
  /// **'Debtor'**
  String get debtorLabel;

  /// No description provided for @transactionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Date:'**
  String get transactionDateLabel;

  /// No description provided for @settledStatus.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settledStatus;

  /// No description provided for @installmentsPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'installments paid'**
  String get installmentsPaidLabel;

  /// No description provided for @appMonogram.
  ///
  /// In en, this message translates to:
  /// **'HK'**
  String get appMonogram;

  /// No description provided for @assetTypeGoldCoinEmami.
  ///
  /// In en, this message translates to:
  /// **'Gold Coin (Emami)'**
  String get assetTypeGoldCoinEmami;

  /// No description provided for @assetTypeGoldCoinBahar.
  ///
  /// In en, this message translates to:
  /// **'Gold Coin (Bahar)'**
  String get assetTypeGoldCoinBahar;

  /// No description provided for @deleteBudgetAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Budget'**
  String get deleteBudgetAction;

  /// No description provided for @millionSuffix.
  ///
  /// In en, this message translates to:
  /// **'Million'**
  String get millionSuffix;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @noCategoriesInSection.
  ///
  /// In en, this message translates to:
  /// **'No categories in this section'**
  String get noCategoriesInSection;

  /// No description provided for @googleDriveEmailPrompt.
  ///
  /// In en, this message translates to:
  /// **'To link your account and enable Google Drive backups, enter your Google email:'**
  String get googleDriveEmailPrompt;

  /// No description provided for @restoreGoogleDriveDesc.
  ///
  /// In en, this message translates to:
  /// **'Securely restore backup files with verified integrity'**
  String get restoreGoogleDriveDesc;

  /// No description provided for @pickBackupFileDesc.
  ///
  /// In en, this message translates to:
  /// **'Select json backup file from Google Drive or device storage'**
  String get pickBackupFileDesc;

  /// No description provided for @backupExportSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your financial data was successfully exported and copied to clipboard. You can store it safely.'**
  String get backupExportSuccessDesc;

  /// No description provided for @autoSyncFrequencySavedToast.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup frequency set to \"{label}\".'**
  String autoSyncFrequencySavedToast(String label);

  /// No description provided for @expenseAndIncomeCategoriesSuffix.
  ///
  /// In en, this message translates to:
  /// **'Income & Expense Categories'**
  String get expenseAndIncomeCategoriesSuffix;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @loansNav.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loansNav;

  /// No description provided for @savingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings Goals'**
  String get savingsGoals;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup Successful'**
  String get backupSuccess;

  /// No description provided for @darkModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkModeTitle;

  /// No description provided for @saveLocalBackupToPhone.
  ///
  /// In en, this message translates to:
  /// **'Save Backup File to Phone Storage'**
  String get saveLocalBackupToPhone;

  /// No description provided for @saveLocalBackupToPhoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose destination folder (Downloads / Files) and keep an on-device archive copy'**
  String get saveLocalBackupToPhoneDesc;

  /// No description provided for @shareLocalBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Share Backup File (.json)'**
  String get shareLocalBackupFile;

  /// No description provided for @copyBackupJsonClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy Backup JSON to Clipboard'**
  String get copyBackupJsonClipboard;

  /// No description provided for @saveBackupDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save HesabKetab Backup File'**
  String get saveBackupDialogTitle;

  /// No description provided for @localBackupSavedToDevice.
  ///
  /// In en, this message translates to:
  /// **'Backup file saved to phone storage ({fileName})'**
  String localBackupSavedToDevice(String fileName);

  /// No description provided for @localBackupSavedArchiveOnly.
  ///
  /// In en, this message translates to:
  /// **'Folder selection cancelled; backup was still saved to internal device archive ({fileName}).'**
  String localBackupSavedArchiveOnly(String fileName);

  /// No description provided for @localBackupSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error saving backup file to device'**
  String get localBackupSaveError;

  /// No description provided for @localBackupsArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Local Backups on Device'**
  String get localBackupsArchiveTitle;

  /// No description provided for @noLocalBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No local backup files saved on this device yet.'**
  String get noLocalBackupsFound;

  /// No description provided for @pasteBackupJsonOption.
  ///
  /// In en, this message translates to:
  /// **'Restore by Pasting JSON Code'**
  String get pasteBackupJsonOption;

  /// No description provided for @pasteBackupJsonOptionDesc.
  ///
  /// In en, this message translates to:
  /// **'Paste copied backup JSON text directly from clipboard'**
  String get pasteBackupJsonOptionDesc;

  /// No description provided for @deleteLocalBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Local Backup File'**
  String get deleteLocalBackupTitle;

  /// No description provided for @deleteLocalBackupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete local backup \"{fileName}\" from device storage?'**
  String deleteLocalBackupConfirm(String fileName);

  /// No description provided for @localBackupDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Local backup file deleted.'**
  String get localBackupDeletedToast;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
