import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:okji/Constant/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log('Client FCM Background message: ${message.messageId}, data: ${message.data}');

  if (message.notification == null) {
    await NotificationService.initLocalOnly();
    await NotificationService.showLocalNotification(message);
  }
}

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;
  static final Map<String, int> _recentNotifications = {};

  static bool _isDuplicateMessage(RemoteMessage message) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _recentNotifications.removeWhere((_, ts) => now - ts > 15000);

    final type = (message.data['type'] ?? '').toString();
    final bookingId = (message.data['bookingId'] ?? message.data['referenceId'] ?? '').toString();
    final title = (message.notification?.title ?? message.data['title'] ?? '').toString();
    final body = (message.notification?.body ?? message.data['body'] ?? '').toString();
    final dedupKey = bookingId.isNotEmpty
        ? '$type|$bookingId|$title'
        : '${message.messageId ?? ''}|$type|$title|$body';

    if (dedupKey.replaceAll('|', '').isEmpty) return false;
    final prevTs = _recentNotifications[dedupKey];
    if (prevTs != null && now - prevTs <= 15000) {
      log('Skipping duplicate Client FCM notification: $dedupKey');
      return true;
    }
    _recentNotifications[dedupKey] = now;
    return false;
  }

  static const String _defaultChannelId = 'high_importance_channel';

  static const AndroidNotificationChannel _defaultChannel =
      AndroidNotificationChannel(
        _defaultChannelId,
        'OKJI Notifications',
        description: 'Default notifications for booking status updates.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

  static Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    await _requestPermission();
    await initLocalOnly();
    await _getFcmToken();

    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );

    _listenForeground();
  }

  static Future<void> initLocalOnly() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    if (Platform.isAndroid) {
      final plugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await plugin?.createNotificationChannel(_defaultChannel);
    }
  }

  static Future<void> _requestPermission() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> showLocalNotification(RemoteMessage message) async {
    final title =
        message.notification?.title ??
        message.data['title'] ??
        'OKJI Booking Update';
    final body =
        message.notification?.body ??
        message.data['body'] ??
        message.data['message'] ??
        'You have a new booking status update.';

    const androidDetails = AndroidNotificationDetails(
      _defaultChannelId,
      'OKJI Notifications',
      channelDescription: 'Default notifications for booking status updates.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final bookingIdStr = (message.data['bookingId'] ?? '').toString();
    final typeStr = (message.data['type'] ?? '').toString();
    final notificationId = bookingIdStr.isNotEmpty
        ? '$typeStr:$bookingIdStr'.hashCode.abs().remainder(100000)
        : DateTime.now().millisecondsSinceEpoch.remainder(100000);
    await _localNotifications.show(
      notificationId,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  }

  static Future<String> _getDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'ios_device';
      }
    } catch (e) {
      log('Error getting deviceId: $e');
    }
    return 'unknown_device';
  }

  static Future<void> syncTokenWithServer([String? tokenOverride]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('token');
      if (authToken == null || authToken.isEmpty) {
        return;
      }

      String? fcmToken = tokenOverride ?? prefs.getString('fcmToken');
      if (fcmToken == null || fcmToken.isEmpty) {
        fcmToken = await _firebaseMessaging.getToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          await prefs.setString('fcmToken', fcmToken);
        }
      }

      if (fcmToken == null || fcmToken.isEmpty) return;

      final deviceType = Platform.isIOS ? 'ios' : 'android';
      final deviceId = await _getDeviceId();
      await HomeApi().notificationApi(fcmToken, deviceType, deviceId);
      log('Client FCM token synced with backend ($deviceId)');
    } catch (e) {
      log('Failed to sync client FCM token with backend: $e');
    }
  }

  static Future<void> _getFcmToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      log('CLIENT FCM TOKEN: $token');
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcmToken', token);
        await syncTokenWithServer(token);
      }
    } catch (e) {
      log('Error getting Client FCM token: $e');
    }

    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      log('CLIENT FCM TOKEN REFRESHED: $newToken');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcmToken', newToken);
      await syncTokenWithServer(newToken);
    });
  }

  static void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('CLIENT FOREGROUND FCM MESSAGE: ${message.notification?.title}');
      if (_isDuplicateMessage(message)) {
        return;
      }
      await showLocalNotification(message);
    });
  }
}
