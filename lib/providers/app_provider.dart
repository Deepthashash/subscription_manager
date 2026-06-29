import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../models/sms_transaction.dart';
import '../models/budget.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/sms_service.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final SmsService _smsService = SmsService();
  final NotificationService _notificationService = NotificationService();

  List<Subscription> _subscriptions = [];
  List<SmsTransaction> _smsTransactions = [];
  Budget? _budget;
  bool _isLoading = false;
  String? _error;

  List<Subscription> get subscriptions => _subscriptions;
  List<SmsTransaction> get smsTransactions => _smsTransactions;
  Budget? get budget => _budget;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isOverBudget {
    if (_budget == null) return false;
    return totalMonthlySpend > _budget!.monthlyLimit;
  }

  double get budgetRemaining {
    if (_budget == null) return 0;
    return _budget!.monthlyLimit - totalMonthlySpend;
  }

  List<Subscription> get activeSubscriptions =>
      _subscriptions.where((s) => s.isActive).toList();

  List<Subscription> get upcomingRenewals => _subscriptions
      .where((s) => s.isActive && (s.isRenewalSoon || s.isOverdue))
      .toList();

  double get totalMonthlySpend {
    return activeSubscriptions.fold(0, (sum, s) => sum + s.monthlyCost);
  }

  double get totalYearlySpend {
    return activeSubscriptions.fold(0, (sum, s) => sum + s.yearlyCost);
  }

  Map<String, double> get categorySpend {
    final map = <String, double>{};
    for (final sub in activeSubscriptions) {
      map[sub.category] = (map[sub.category] ?? 0) + sub.monthlyCost;
    }
    return map;
  }

  Future<void> loadData() async {
    _setLoading(true);
    try {
      _subscriptions = await _db.getSubscriptions();
      _smsTransactions = await _db.getSmsTransactions();
      _budget = await _db.getBudget();
      _error = null;
    } catch (e) {
      _error = 'Failed to load data: $e';
    }
    _setLoading(false);
  }

  Future<void> setBudget(double monthlyLimit) async {
    final budget = Budget(monthlyLimit: monthlyLimit);
    await _db.insertOrUpdateBudget(budget);
    _budget = budget;
    notifyListeners();
  }

  Future<void> addSubscription(Subscription subscription) async {
    final id = await _db.insertSubscription(subscription);
    final saved = subscription.copyWith(id: id);
    _subscriptions.add(saved);
    _subscriptions.sort((a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate));
    await _scheduleRenewalNotification(saved);
    await _checkBudgetAlert();
    notifyListeners();
  }

  Future<void> updateSubscription(Subscription subscription) async {
    await _db.updateSubscription(subscription);
    final index = _subscriptions.indexWhere((s) => s.id == subscription.id);
    if (index >= 0) {
      _subscriptions[index] = subscription;
      _subscriptions.sort((a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate));
    }
    await _scheduleRenewalNotification(subscription);
    await _checkBudgetAlert();
    notifyListeners();
  }

  Future<void> deleteSubscription(int id) async {
    await _db.deleteSubscription(id);
    _subscriptions.removeWhere((s) => s.id == id);
    await _notificationService.cancelNotification(id);
    notifyListeners();
  }

  Future<void> toggleSubscriptionActive(Subscription subscription) async {
    final updated = subscription.copyWith(isActive: !subscription.isActive);
    await updateSubscription(updated);
  }

  Future<void> scanSmsForSubscriptions() async {
    _setLoading(true);
    try {
      final messages = await _smsService.getInboxMessages();
      final transactions = _smsService.parseTransactions(messages);

      for (final tx in transactions) {
        if (await _smsTransactionExists(tx)) continue;

        await _db.insertSmsTransaction(tx);
        _smsTransactions.add(tx);

        if (_smsService.isRecurringCandidate(tx)) {
          await _createSubscriptionFromTransaction(tx);
        }
      }
      _error = null;
    } catch (e) {
      _error = 'SMS scan failed: $e';
    }
    _setLoading(false);
  }

  Future<bool> _smsTransactionExists(SmsTransaction tx) async {
    return _smsTransactions.any((existing) =>
        existing.sender == tx.sender &&
        existing.body == tx.body &&
        existing.date.isAtSameMomentAs(tx.date));
  }

  Future<void> _createSubscriptionFromTransaction(SmsTransaction tx) async {
    if (tx.amount == null || tx.detectedMerchant == null) return;

    final name = _cleanMerchantName(tx.detectedMerchant!);
    final exists = _subscriptions.any((s) =>
        s.name.toLowerCase() == name.toLowerCase() ||
        (s.accountNumber != null &&
            s.accountNumber == tx.accountNumber &&
            s.name.toLowerCase() == name.toLowerCase()));

    if (exists) return;

    final now = DateTime.now();
    final nextRenewal = DateTime(now.year, now.month + 1, now.day);

    final subscription = Subscription(
      name: name,
      amount: tx.amount!,
      currency: 'USD',
      cycle: BillingCycle.monthly,
      startDate: tx.date,
      nextRenewalDate: nextRenewal,
      category: 'Auto-detected',
      paymentMethod: 'SMS detected',
      accountNumber: tx.accountNumber,
      isAutoDetected: true,
      isActive: true,
    );

    await addSubscription(subscription);
  }

  String _cleanMerchantName(String name) {
    return name
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .split(' ')
        .take(4)
        .join(' ');
  }

  Future<void> _scheduleRenewalNotification(Subscription subscription) async {
    if (subscription.id == null || !subscription.isActive) return;
    await _notificationService.scheduleRenewalNotification(
      id: subscription.id!,
      subscriptionName: subscription.name,
      amount: subscription.amount,
      currency: subscription.currency,
      renewalDate: subscription.nextRenewalDate,
    );
  }

  Future<void> _checkBudgetAlert() async {
    if (_budget == null || !isOverBudget) return;
    await _notificationService.showBudgetAlert(
      totalSpend: totalMonthlySpend,
      budgetLimit: _budget!.monthlyLimit,
      currency: _budget!.currency,
    );
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _db.close();
    super.dispose();
  }
}
