import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
//import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzData;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initNotifications() async {
    if(_isInitialized) return;

    tzData.initializeTimeZones();
    //final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    //tz.setLocalLocation(tz.getLocation(currentTimeZone));

    const AndroidInitializationSettings initSettingsAndroid = AndroidInitializationSettings('@mipmap/launcher_icon');
    const DarwinInitializationSettings initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initializationSettings = InitializationSettings(android: initSettingsAndroid, iOS: initSettingsIOS);
    await notificationsPlugin.initialize(initializationSettings);
    tzData.initializeTimeZones();

    final status = await Permission.notification.status;
    if (!status.isGranted) {
      await Permission.notification.request();
   }
  }

  NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'mood_reminder_channel',
        'Mood Reminder',
        channelDescription: 'Daily mood reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
    }) async {
    await notificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails(),
    );
  }

  // Future<void> scheduleNotification({
  //   int id = 0,
  //   String? title,
  //   String? body,
  //   required bool hasMoodToday
  //   }) async {
    
  //   final now = tz.TZDateTime.now(tz.local);

  //   var scheduledDate = tz.TZDateTime.local(now.year, now.month, now.day, 23, 20); // 5 PM local time

  //   await notificationsPlugin.zonedSchedule(
  //     id,
  //     title,
  //     body,
  //     scheduledDate,
  //     notificationDetails(),

  //     //uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
  //     androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  //     matchDateTimeComponents: DateTimeComponents.time,
  //   );
  //   print('Notification scheduled for ${scheduledDate.toLocal()}');
  // }

  Future<void> scheduleNotification({required bool hasMoodToday}) async {
    tzData.initializeTimeZones();
    final now = DateTime.now();

    if (!hasMoodToday) {
      await notificationsPlugin.zonedSchedule(
        0,
        'How are you feeling today?',
        'Don\'t forget to log your mood today!',
        tz.TZDateTime.local(now.year, now.month, now.day, 17, 00),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'mood_reminder_channel',
            'Mood Reminder',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time
      );
    }
  }

//   Future<void> scheduleTestNotification() async {
//   final now = DateTime.now();
//   await notificationsPlugin.zonedSchedule(
//     1, // ID (different from daily reminder!)
//     'Test Notification',
//     'This is a test notification 🐾',
//     tz.TZDateTime.from(now.add(const Duration(seconds: 5)), tz.local), // after 5 seconds
//     const NotificationDetails(
//       android: AndroidNotificationDetails(
//         'test_channel',
//         'Test Notifications',
//         importance: Importance.max,
//         priority: Priority.high,
//       ),
//     ),
//     androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//     matchDateTimeComponents: null, // Only once!
//   );
// }

}