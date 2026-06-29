import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  factory NotificationService() => _instance;

  NotificationService._internal();

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
    _initialized = true;
  }

  Future<void> showRenewalNotification({
    required String subscriptionName,
    required double amount,
    required String currency,
    required int hoursBefore,
  }) async {
    await init();

    const androidDetails = AndroidNotificationDetails(
      'renewal_channel',
      'Subscription Renewals',
      channelDescription: 'Alerts before subscriptions renew',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    await _notifications.show(
      subscriptionName.hashCode,
      'Upcoming renewal: $subscriptionName',
      '$subscriptionName will renew in $hoursBefore hour(s). Amount: $currency $amount.',
      const NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
    );
  }

  Future<void> scheduleRenewalNotification({
    required int id,
    required String subscriptionName,
    required double amount,
    required String currency,
    required DateTime renewalDate,
  }) async {
    await init();

    final scheduledDate = tz.TZDateTime.from(
      renewalDate.subtract(const Duration(hours: 24)),
      tz.local,
    );

    if (scheduledDate.isBefore(DateTime.now())) return;

    const androidDetails = AndroidNotificationDetails(
      'renewal_channel',
      'Subscription Renewals',
      channelDescription: 'Alerts before subscriptions renew',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    await _notifications.zonedSchedule(
      id,
      'Upcoming renewal: $subscriptionName',
      '$subscriptionName renews tomorrow. Amount: $currency $amount.',
      scheduledDate,
      const NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showBudgetAlert({
    required double totalSpend,
    required double budgetLimit,
    required String currency,
  }) async {
    await init();

    const androidDetails = AndroidNotificationDetails(
      'budget_channel',
      'Budget Alerts',
      channelDescription: 'Alerts when subscription spending exceeds budget',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    await _notifications.show(
      'budget_alert'.hashCode,
      'Budget exceeded',
      'Your subscriptions total $currency ${totalSpend.toStringAsFixed(2)} / $currency ${budgetLimit.toStringAsFixed(2)} per month.',
      const NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
