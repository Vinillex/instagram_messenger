import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_constants.dart';

/// Wraps flutter_local_notifications so a new DM can raise a system
/// notification. This runs the moment a message arrives while the app is
/// alive (foreground or backgrounded); reliable notifications while the
/// app is fully terminated require a push channel (e.g. Firebase Cloud
/// Messaging fed by the Graph API webhook) which is outside the scope of
/// what a device-only client can do — the integration point is
/// [initialize], where an FCM background handler would be registered.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize({void Function(String? payload)? onTapped}) async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (response) {
        onTapped?.call(response.payload);
      },
    );

    const androidChannel = AndroidNotificationChannel(
      AppConstants.newMessageNotificationChannelId,
      AppConstants.newMessageNotificationChannelName,
      description: AppConstants.newMessageNotificationChannelDescription,
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    final androidGranted = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    final iosGranted = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    return (androidGranted ?? true) && (iosGranted ?? true);
  }

  Future<void> showNewMessageNotification({
    required String conversationId,
    required String senderName,
    required String preview,
  }) async {
    if (!_initialized) {
      if (kDebugMode) {
        debugPrint(
            'NotificationService.showNewMessageNotification called before initialize()');
      }
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      AppConstants.newMessageNotificationChannelId,
      AppConstants.newMessageNotificationChannelName,
      channelDescription: AppConstants.newMessageNotificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.message,
    );
    const iosDetails =
        DarwinNotificationDetails(presentAlert: true, presentSound: true);

    await _plugin.show(
      conversationId.hashCode,
      senderName,
      preview,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: conversationId,
    );
  }
}
