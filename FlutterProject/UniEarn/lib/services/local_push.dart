import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Thin wrapper around `flutter_local_notifications` so the app can trigger
/// OS-level push notifications from mock events (e.g. when a new in-app
/// notification lands).
class LocalPush {
  LocalPush._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _inited = false;

  static Future<void> init() async {
    if (_inited) return;
    if (kIsWeb) {
      _inited = true;
      return;
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings =
        InitializationSettings(android: android, iOS: darwin, macOS: darwin);
    await _plugin.initialize(settings);

    // Android 13+ needs runtime permission request.
    if (!kIsWeb && Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
    if (!kIsWeb && Platform.isIOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
    _inited = true;
  }

  static const _androidChannel = AndroidNotificationDetails(
    'uniearn_default',
    'UniEarn 通知',
    channelDescription: '任務、聊天、撥款等即時通知',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const _darwinChannel = DarwinNotificationDetails();

  /// Show a one-shot notification.
  static Future<void> show({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_inited) return;
    if (kIsWeb) return;
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
      title,
      body,
      const NotificationDetails(android: _androidChannel, iOS: _darwinChannel),
      payload: payload,
    );
  }
}
