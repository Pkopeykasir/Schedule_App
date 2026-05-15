import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance =
      NotificationService._();

  final FlutterLocalNotificationsPlugin
      flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Инициализация
  Future<void> init() async {
    tz_data.initializeTimeZones();

    await Permission.notification.request();

    const androidSettings =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await flutterLocalNotificationsPlugin
        .initialize(settings);
  }

  // Показ обычного уведомления
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,

      const NotificationDetails(
        android: AndroidNotificationDetails(
          'planner_channel',
          'Planner Notifications',

          channelDescription:
              'Уведомления задач',

          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  // Отложенное уведомление
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    await flutterLocalNotificationsPlugin
        .zonedSchedule(
      id,
      title,
      body,

      tz.TZDateTime.from(
        scheduledDate,
        tz.local,
      ),

      const NotificationDetails(
        android: AndroidNotificationDetails(
          'planner_channel',
          'Planner Notifications',

          channelDescription:
              'Уведомления задач',

          importance: Importance.max,
          priority: Priority.high,
        ),
      ),

      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,

      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation
              .absoluteTime,
    );
  }
}