import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  late FlutterLocalNotificationsPlugin _notificationsPlugin;

  NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  Future<void> init() async {
    _notificationsPlugin = FlutterLocalNotificationsPlugin();
    
    // Initialize timezone data
    tzdata.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iOSSettings =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );

    // Request Android permission
    await _requestAndroidPermission();
  }

  Future<void> _requestAndroidPermission() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    // Handle notification tap
  }

  /// Schedule a notification for a specific date and time
  Future<void> scheduleTaskNotification({
    required int taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    try {
      // Calculate notification time: 1 hour before, but not in the past
      final oneHourBefore = dueDate.subtract(const Duration(hours: 1));
      final notificationTime = oneHourBefore.isBefore(DateTime.now())
          ? DateTime.now().add(const Duration(seconds: 10)) // Schedule for 10 seconds from now if time is in past
          : oneHourBefore;
      
      // Don't schedule if the time is still in the past
      if (notificationTime.isBefore(DateTime.now())) {
        print('⚠️ Notification time is in the past, skipping: $notificationTime');
        return;
      }

      final androidDetails = AndroidNotificationDetails(
        'task_channel',
        'Task Reminders',
        channelDescription: 'Notifications for task due dates',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'Task Reminder',
        styleInformation: const BigTextStyleInformation(''),
      );

      const iOSDetails = DarwinNotificationDetails(
        sound: 'default',
        presentSound: true,
        presentAlert: true,
        presentBadge: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iOSDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        taskId,
        'Task Reminder',
        'Task "$taskTitle" is due at ${dueDate.hour}:${dueDate.minute.toString().padLeft(2, '0')}',
        tz.TZDateTime.from(notificationTime, tz.local),
        details,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print('✅ Notification scheduled for task: $taskTitle at $notificationTime');
    } catch (e) {
      print('❌ Error scheduling notification: $e');
    }
  }

  /// Cancel a scheduled notification
  Future<void> cancelTaskNotification(int taskId) async {
    try {
      await _notificationsPlugin.cancel(taskId);
      print('✅ Notification cancelled for task: $taskId');
    } catch (e) {
      print('❌ Error cancelling notification: $e');
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      print('✅ All notifications cancelled');
    } catch (e) {
      print('❌ Error cancelling all notifications: $e');
    }
  }

  /// Send an immediate notification
  Future<void> sendImmediateNotification({
    required String title,
    required String body,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'task_channel',
        'Task Reminders',
        channelDescription: 'Notifications for task due dates',
        importance: Importance.max,
        priority: Priority.high,
      );

      const iOSDetails = DarwinNotificationDetails(
        sound: 'default',
        presentSound: true,
        presentAlert: true,
        presentBadge: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iOSDetails,
      );

      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
      );

      print('✅ Immediate notification sent: $title');
    } catch (e) {
      print('❌ Error sending immediate notification: $e');
    }
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _notificationsPlugin.pendingNotificationRequests();
    } catch (e) {
      print('❌ Error getting pending notifications: $e');
      return [];
    }
  }
}
