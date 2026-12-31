import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import 'reminder_api_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('[FCM] Background message: ${message.notification?.title}');
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'lernedia_notifications',
    'Lernedia Notifications',
    description: 'Learning reminders and updates',
    importance: Importance.max,
  );

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final ReminderApiService _reminderApi = ReminderApiService();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  String? _cachedToken;
  Future<String>? _inFlightTokenFuture;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || !_isSupportedPlatform) return;

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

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

    await androidPlugin?.createNotificationChannel(_channel);
    await androidPlugin?.requestNotificationsPermission();

    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    _messaging.onRegistered.listen((token) {
      if (token.isNotEmpty) {
        _cachedToken = token;
        debugPrint('[FCM] Registered token/ID: $token');
      }
    });

    unawaited(
      _getOrRegisterToken().catchError((Object error) {
        debugPrint('[FCM] Initial registration failed (will retry): $error');
        return '';
      }),
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final notification = message.notification;
      if (notification == null) return;

      final androidDetails = AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.max,
        priority: Priority.high,
      );

      await _localNotifications.show(
        notification.hashCode,
        notification.title ?? 'Lernedia',
        notification.body ?? '',
        NotificationDetails(android: androidDetails),
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(
        '[FCM] Notification tapped: ${message.notification?.title ?? message.data}',
      );
    });

    _initialized = true;
  }

  Future<String> _getOrRegisterToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken!;
    }

    if (_inFlightTokenFuture != null) {
      return _inFlightTokenFuture!;
    }

    final future = () async {
      final tokenFuture = _messaging.onRegistered.first.timeout(
        const Duration(seconds: 20),
      );

      await _messaging.register();
      final token = await tokenFuture;

      if (token.isEmpty) {
        throw Exception('Could not retrieve the FCM device token.');
      }

      _cachedToken = token;
      debugPrint('[FCM] Registered token/ID: $token');
      return token;
    }();

    _inFlightTokenFuture = future;
    try {
      return await future;
    } finally {
      _inFlightTokenFuture = null;
    }
  }

  Future<void> syncReminderSettings({
    required bool enabled,
    required String? reminderTime,
  }) async {
    if (!_isSupportedPlatform) {
      debugPrint('[FCM] Skipping reminder sync on unsupported platform.');
      return;
    }

    final token = await _getOrRegisterToken();

    await _reminderApi.registerDevice(
      fcmToken: token,
      reminderEnabled: enabled,
      reminderTime: reminderTime,
    );
  }
}