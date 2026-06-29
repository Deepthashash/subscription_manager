import 'package:intl/intl.dart';

enum BillingCycle { daily, weekly, monthly, yearly }

class Subscription {
  final int? id;
  final String name;
  final double amount;
  final String currency;
  final BillingCycle cycle;
  final DateTime startDate;
  final DateTime nextRenewalDate;
  final String category;
  final String? paymentMethod;
  final String? accountNumber;
  final String? notes;
  final bool isAutoDetected;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Subscription({
    this.id,
    required this.name,
    required this.amount,
    this.currency = 'USD',
    this.cycle = BillingCycle.monthly,
    required this.startDate,
    required this.nextRenewalDate,
    this.category = 'Other',
    this.paymentMethod,
    this.accountNumber,
    this.notes,
    this.isAutoDetected = false,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Subscription copyWith({
    int? id,
    String? name,
    double? amount,
    String? currency,
    BillingCycle? cycle,
    DateTime? startDate,
    DateTime? nextRenewalDate,
    String? category,
    String? paymentMethod,
    String? accountNumber,
    String? notes,
    bool? isAutoDetected,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      cycle: cycle ?? this.cycle,
      startDate: startDate ?? this.startDate,
      nextRenewalDate: nextRenewalDate ?? this.nextRenewalDate,
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      accountNumber: accountNumber ?? this.accountNumber,
      notes: notes ?? this.notes,
      isAutoDetected: isAutoDetected ?? this.isAutoDetected,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'currency': currency,
      'cycle': cycle.name,
      'startDate': startDate.toIso8601String(),
      'nextRenewalDate': nextRenewalDate.toIso8601String(),
      'category': category,
      'paymentMethod': paymentMethod,
      'accountNumber': accountNumber,
      'notes': notes,
      'isAutoDetected': isAutoDetected ? 1 : 0,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Subscription.fromMap(Map<String, dynamic> map) {
    return Subscription(
      id: map['id'] as int?,
      name: map['name'] as String,
      amount: map['amount'] as double,
      currency: map['currency'] as String? ?? 'USD',
      cycle: BillingCycle.values.firstWhere(
        (e) => e.name == map['cycle'],
        orElse: () => BillingCycle.monthly,
      ),
      startDate: DateTime.parse(map['startDate'] as String),
      nextRenewalDate: DateTime.parse(map['nextRenewalDate'] as String),
      category: map['category'] as String? ?? 'Other',
      paymentMethod: map['paymentMethod'] as String?,
      accountNumber: map['accountNumber'] as String?,
      notes: map['notes'] as String?,
      isAutoDetected: map['isAutoDetected'] == 1,
      isActive: map['isActive'] == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  String get formattedAmount {
    final format = NumberFormat.simpleCurrency(name: currency);
    return format.format(amount);
  }

  String get cycleLabel {
    switch (cycle) {
      case BillingCycle.daily:
        return 'Daily';
      case BillingCycle.weekly:
        return 'Weekly';
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.yearly:
        return 'Yearly';
    }
  }

  double get monthlyCost {
    switch (cycle) {
      case BillingCycle.daily:
        return amount * 30;
      case BillingCycle.weekly:
        return amount * 4.33;
      case BillingCycle.monthly:
        return amount;
      case BillingCycle.yearly:
        return amount / 12;
    }
  }

  double get yearlyCost {
    switch (cycle) {
      case BillingCycle.daily:
        return amount * 365;
      case BillingCycle.weekly:
        return amount * 52;
      case BillingCycle.monthly:
        return amount * 12;
      case BillingCycle.yearly:
        return amount;
    }
  }

  bool get isRenewalSoon {
    final now = DateTime.now();
    final diff = nextRenewalDate.difference(now).inDays;
    return diff >= 0 && diff <= 3;
  }

  bool get isOverdue {
    return nextRenewalDate.isBefore(DateTime.now());
  }
}
