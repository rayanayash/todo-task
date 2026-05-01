import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzData;
import 'package:timezone/timezone.dart' as tz;

class NotiServices {
  final FlutterLocalNotificationsPlugin notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  //Initialize the notifications plugin and timezone once
  Future<void> initNotification() async {
    if(_isInitialized) return; // prevent re-initialization

    // Initialize timezone data and set local timezone
    tzData.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Beirut'));


    //prepare android init settings Android initialization
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    //prepare ios init settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    //init settings
    const initSettings  = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    //finally, initialize plugin
    await notificationsPlugin.initialize(initSettings );

    // Request Android notification permission (Android 13+)
    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _isInitialized = true;
  }

  //notification detail setup
  NotificationDetails _notificationDetails() {
    const androidDetails = AndroidNotificationDetails(
      'daily_channel_id',
      'Daily Notifications',
      channelDescription: 'Daily Notification Channel',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    return const NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  //show notification
  Future<void> showNotification ({
    int id = 0,
    String? title,
    String? body,
  }) async {
    await notificationsPlugin.show(
        id,
        title,
        body,
        _notificationDetails(),
    );
  }
//schedule a notification at specific time
  Future<void> scheduleNotification({
      required int id,
      required String title,
      required String body,
      required DateTime date,

    }) async {
    final now = tz.TZDateTime.now(tz.local);

    //get the current date/time in device's local timezone
    var scheduledDate = tz.TZDateTime.from(date, tz.local);

    // If the scheduled time is in the past, push it forward by 1 minute
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(minutes: 1));
    }

    print("Scheduled at: $scheduledDate");

    //Schedule notification
    await notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // android specific: allow notificcation while device is in low power mode
    );
  }
}
