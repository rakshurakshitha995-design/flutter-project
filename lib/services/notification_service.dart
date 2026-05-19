import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Top-level handler for background FCM messages (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.instance.showLocalNotification(
    title: message.notification?.title ?? 'Emergency Alert',
    body: message.notification?.body ?? '',
    payload: message.data['emergencyId'] ?? '',
  );
}

/// Manages FCM push notifications and local notification display
class NotificationService {
  static NotificationService? _instance;
  NotificationService._();
  static NotificationService get instance => _instance ??= NotificationService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  // Called when notification tapped — your navigator key goes here
  Function(String emergencyId)? onNotificationTap;

  /// Initialize all notification channels and listeners
  Future<void> initialize({Function(String emergencyId)? onTap}) async {
    onNotificationTap = onTap;

    // Request notification permissions
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );

    // Get FCM token for this device
    _fcmToken = await _fcm.getToken();

    // Subscribe to emergency topic
    await _fcm.subscribeToTopic(AppConstants.topicEmergency);

    // Android notification channel setup
    const androidChannel = AndroidNotificationChannel(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      description: AppConstants.notifChannelDesc,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    final androidPlugin = _localNotif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(androidChannel);

    // Initialize local notifications
    const initSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );

    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        final emergencyId = details.payload ?? '';
        if (emergencyId.isNotEmpty && onNotificationTap != null) {
          onNotificationTap!(emergencyId);
        }
      },
    );

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Foreground message listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showLocalNotification(
        title: message.notification?.title ?? 'Emergency Alert',
        body: message.notification?.body ?? '',
        payload: message.data['emergencyId'] ?? '',
      );
    });

    // Notification tap while app was in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final emergencyId = message.data['emergencyId'] ?? '';
      if (emergencyId.isNotEmpty && onNotificationTap != null) {
        onNotificationTap!(emergencyId);
      }
    });

    // Token refresh listener
    _fcm.onTokenRefresh.listen((token) {
      _fcmToken = token;
    });
  }

  /// Display a high-priority local notification
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String payload = '',
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      channelDescription: AppConstants.notifChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFD32F2F),
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _localNotif.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Send emergency alert notification
  /// NOTE: In production, this would call a Cloud Function / server endpoint.
  /// For demo, we show a local notification to simulate the broadcast.
  Future<void> sendEmergencyAlert({
    required String title,
    required String body,
    required String emergencyId,
    required List<String> contactPhones,
    required List<String> volunteerUids,
  }) async {
    // Show local notification (demo mode)
    await showLocalNotification(
      title: title,
      body: body,
      payload: emergencyId,
    );
    // TODO: In production, call a Cloud Function that sends FCM to
    // each contact/volunteer's FCM token stored in Firestore.
  }
}
