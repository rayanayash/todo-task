import 'package:permission_handler/permission_handler.dart';
import 'package:todo_tasks_app/noti_services.dart';
import 'package:todo_tasks_app/screens/home_screen.dart';
import 'package:flutter/material.dart';
//import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzData;
import 'package:timezone/timezone.dart' as tz;

/* This must be a top-level function — NOT inside any class
void alarmCallback(int id) async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Create a NotiServices instance
  final noti = NotiServices();
  await noti.initNotification();

  // Show a notification
  await noti.showNotification(
    id: DateTime.now().millisecondsSinceEpoch ~/ 1000, // unique id
    title: "Task Reminder",
    body: "Don't forget your task!",
  );
}*/

void main() async  {
  WidgetsFlutterBinding.ensureInitialized();


  // Initialize AlarmManager
 // await AndroidAlarmManager.initialize();

  final noti = NotiServices();

  //init notifications
  await noti.initNotification();

  tzData.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Beirut'));


  runApp(MyApp(noti));
}

class MyApp extends StatefulWidget {
  final NotiServices noti;

  MyApp(this.noti);


  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  // Request notification permissions (Android 13+)
  Future<void> _requestPermissions() async {
    // Request Android 13+ POST_NOTIFICATIONS permission
    if (await Permission.notification.request().isDenied) {
      print('Notification permission denied');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Todo App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
        home: HomeScreen(noti: widget.noti),
    );
  }
}

