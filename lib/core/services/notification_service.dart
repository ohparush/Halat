import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
  }

  static Future<void> scheduleDailySummary(int hour, int minute) async {
    await cancelDailySummary();

    // Use periodic notification as a simpler approach
    // For exact daily scheduling, we'd need android_alarm_manager or similar
    await _plugin.periodicallyShow(
      0,
      'Halat Daily Summary',
      'Time to review your day! Check what you accomplished.',
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_summary',
          'Daily Summary',
          channelDescription: 'Daily activity summary notification',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancelDailySummary() async {
    await _plugin.cancel(0);
  }

  static Future<void> showTestNotification() async {
    await _plugin.show(
      99,
      'Halat',
      'Notifications are working!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'test',
          'Test',
          channelDescription: 'Test notifications',
        ),
      ),
    );
  }
}
