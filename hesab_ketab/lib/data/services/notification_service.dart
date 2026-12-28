import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/utils/currency_formatter.dart';
import '../models/loan_model.dart';
import '../models/planned_expense_model.dart';
import '../models/credit_wallet_model.dart';
import '../models/commitment_model.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _loanChannelId = 'hesab_ketab_loans';
  static const String _plannedChannelId = 'hesab_ketab_planned';
  static const String _testChannelId = 'hesab_ketab_test';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isTestEnv {
    if (kIsWeb) return false;
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  Future<void> init() async {
    if (_initialized || _isTestEnv || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (_) {
      // Ignore initialization failures in unsupported/headless environments.
    }
  }

  Future<bool> requestPermissions() async {
    if (_isTestEnv || kIsWeb) return false;
    if (!_initialized) await init();
    if (!_initialized) return false;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  NotificationDetails _details({
    required String channelId,
    required String channelName,
    required String channelDesc,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  Future<bool> showTestNotification({bool isPersian = true}) async {
    if (_isTestEnv || kIsWeb) return false;
    if (!_initialized) await init();
    if (!_initialized) return false;

    final granted = await requestPermissions();
    if (!granted) return false;

    try {
      await _plugin.show(
        990001,
        isPersian ? 'حساب کتاب • اعلان تستی' : 'Hesab Ketab • Test Notification',
        isPersian
            ? 'سیستم اعلان و یادآور اقساط و خریدهای آتی با موفقیت فعال است.'
            : 'Notification and due-date reminder system is active and working.',
        _details(
          channelId: _testChannelId,
          channelName: isPersian ? 'اعلان تستی' : 'Test Notifications',
          channelDesc: isPersian ? 'بررسی عملکرد اعلان‌های برنامه' : 'Verify notification delivery',
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> syncScheduledReminders({
    required List<LoanModel> loans,
    required List<PlannedExpenseModel> plannedExpenses,
    List<CreditWalletModel> creditWallets = const [],
    List<CreditPurchasePlan> creditPlans = const [],
    List<CommitmentModel> commitments = const [],
    required bool loanNotificationsEnabled,
    required int loanLeadDays,
    bool isPersian = true,
  }) async {
    if (_isTestEnv || kIsWeb) return;
    if (!_initialized) await init();
    if (!_initialized) return;

    try {
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);
      int nextId = 1000;

      if (loanNotificationsEnabled) {
        final loanDetails = _details(
          channelId: _loanChannelId,
          channelName: isPersian ? 'یادآور اقساط وام' : 'Loan Reminders',
          channelDesc: isPersian ? 'یادآوری سررسید اقساط وام' : 'Loan installment due reminders',
        );
        for (final loan in loans) {
          if (loan.isFullyPaid) continue;
          final due = loan.nextDueDate;
          final target = due.subtract(Duration(days: loanLeadDays));
          final scheduled = tz.TZDateTime(
            tz.local,
            target.year,
            target.month,
            target.day,
            9,
            0,
          );
          if (!scheduled.isAfter(now)) continue;

          final amountStr = CurrencyFormatter.formatAmount(
            loan.installmentAmount,
            currency: isPersian ? 'تومان' : 'IRT',
            usePersianDigits: isPersian,
          );
          await _plugin.zonedSchedule(
            nextId++,
            isPersian ? 'یادآور قسط وام: ${loan.name}' : 'Loan Due: ${loan.name}',
            isPersian
                ? 'مبلغ قسط: $amountStr • سررسید نزدیک است'
                : 'Installment: $amountStr • Due soon',
            scheduled,
            loanDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }

      final plannedDetails = _details(
        channelId: _plannedChannelId,
        channelName: isPersian ? 'یادآور خریدها و هزینه‌های آتی' : 'Planned Expense Reminders',
        channelDesc: isPersian ? 'یادآوری هزینه‌های برنامه‌ریزی‌شده' : 'Planned expense due reminders',
      );
      for (final item in plannedExpenses) {
        if (item.isCompleted || !item.remindMe) continue;
        final scheduled = tz.TZDateTime(
          tz.local,
          item.dueDate.year,
          item.dueDate.month,
          item.dueDate.day,
          9,
          0,
        );
        if (!scheduled.isAfter(now)) continue;

        final amountStr = CurrencyFormatter.formatAmount(
          item.amount,
          currency: isPersian ? 'تومان' : 'IRT',
          usePersianDigits: isPersian,
        );
        await _plugin.zonedSchedule(
          nextId++,
          isPersian ? 'یادآور هزینه آتی: ${item.title}' : 'Planned Expense: ${item.title}',
          isPersian
              ? 'مبلغ برنامه‌ریزی‌شده: $amountStr'
              : 'Planned amount: $amountStr',
          scheduled,
          plannedDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }

      if (loanNotificationsEnabled && creditPlans.isNotEmpty) {
        final creditDetails = _details(
          channelId: 'hesab_ketab_credit',
          channelName: isPersian ? 'یادآور اقساط اعتباری (BNPL)' : 'Credit Wallet Reminders',
          channelDesc: isPersian ? 'یادآوری سررسید اسنپ‌پی، دیجی‌پی و ...' : 'BNPL due date reminders',
        );
        final walletMap = {for (final w in creditWallets) w.id: w};
        for (final plan in creditPlans) {
          if (plan.isFullyPaid) continue;
          final wallet = walletMap[plan.walletId];
          final target = plan.nextDueDate.subtract(Duration(days: loanLeadDays));
          final scheduled = tz.TZDateTime(
            tz.local,
            target.year,
            target.month,
            target.day,
            9,
            0,
          );
          if (!scheduled.isAfter(now)) continue;

          final amountStr = CurrencyFormatter.formatAmount(
            plan.installmentAmount,
            currency: isPersian ? 'تومان' : 'IRT',
            usePersianDigits: isPersian,
          );
          final wName = wallet?.name ?? (isPersian ? 'کیف پول اعتباری' : 'Credit Wallet');
          await _plugin.zonedSchedule(
            nextId++,
            isPersian ? 'سررسید $wName: ${plan.title}' : '$wName Due: ${plan.title}',
            isPersian
                ? 'مبلغ قسط: $amountStr • مهلت تسویه بدون جریمه نزدیک است'
                : 'Installment: $amountStr • Due soon',
            scheduled,
            creditDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }

      if (loanNotificationsEnabled && commitments.isNotEmpty) {
        final commitDetails = _details(
          channelId: 'hesab_ketab_commitments',
          channelName: isPersian ? 'یادآور اقساط و تعهدات' : 'Commitments & Installments',
          channelDesc: isPersian ? 'یادآوری سررسید بیمه، خرید قسطی و صندوق' : 'Commitment installment reminders',
        );
        for (final c in commitments) {
          final nextInst = c.nextUnpaidInstallment;
          if (nextInst == null) continue;
          final target = nextInst.dueDate.subtract(Duration(days: loanLeadDays));
          final scheduled = tz.TZDateTime(
            tz.local,
            target.year,
            target.month,
            target.day,
            9,
            0,
          );
          if (!scheduled.isAfter(now)) continue;

          final amountStr = CurrencyFormatter.formatAmount(
            nextInst.amount,
            currency: isPersian ? 'تومان' : 'IRT',
            usePersianDigits: isPersian,
          );
          await _plugin.zonedSchedule(
            nextId++,
            isPersian ? 'سررسید ${c.title}' : 'Due: ${c.title}',
            isPersian
                ? 'قسط ${CurrencyFormatter.formatDigits(nextInst.index, usePersianDigits: true)}: $amountStr'
                : 'Installment ${nextInst.index}: $amountStr',
            scheduled,
            commitDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (_) {
      // Ignore scheduling errors if OS denies background alarms.
    }
  }
}
