import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // 🔥 INIT
  static Future<void> init() async {
    // 🔔 Request permission (IMPORTANT for Android 13+ & iOS)
    await _firebaseMessaging.requestPermission();

    // 🔥 Android Initialization
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidInit,
    );

    await _localNotifications.initialize(initSettings);

    // 🔥 CREATE NOTIFICATION CHANNEL (REQUIRED)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'channel_id',
      'NearBite Notifications',
      description: 'This channel is used for important notifications',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // 🔥 FOREGROUND MESSAGE LISTENER
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;

      if (notification != null) {
        showNotification(
          notification.title ?? "NearBite",
          notification.body ?? "",
        );
      }
    });
  }

  // 🔥 SHOW NOTIFICATION
  static Future<void> showNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'NearBite Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      0,
      title,
      body,
      details,
    );
  }
}