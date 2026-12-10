import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'reminder_api_service.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final ReminderApiService _reminderApi = ReminderApiService();

  Future<String>? _tokenFuture;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(initializationSettings);

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();

    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    _tokenFuture = _registerAndGetToken();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final notification = message.notification;

      if (notification == null) return;

      const androidDetails = AndroidNotificationDetails(
        'lernedia_notifications',
        'Lernedia Notifications',
        channelDescription: 'Learning reminders and updates',
        importance: Importance.max,
        priority: Priority.high,
      );

      const notificationDetails = NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        notification.hashCode,
        notification.title ?? 'Lernedia',
        notification.body ?? '',
        notificationDetails,
      );
    });

    _initialized = true;
  }

  Future<String> _registerAndGetToken() async {
    final tokenFuture = _messaging.onRegistered.first.timeout(
      const Duration(seconds: 20),
    );

    await _messaging.register();

    final token = await tokenFuture;

    if (token.isEmpty) {
      throw Exception('Could not retrieve the FCM device token.');
    }

    return token;
  }

  Future<void> syncReminderSettings({
    required bool enabled,
    required String? reminderTime,
  }) async {
    final token = await (_tokenFuture ??= _registerAndGetToken());

    await _reminderApi.registerDevice(
      fcmToken: token,
      reminderEnabled: enabled,
      reminderTime: reminderTime,
    );
  }
}
