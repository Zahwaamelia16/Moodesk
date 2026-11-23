
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'local_notification_service.dart';
import 'auth_service.dart';

class FirebaseMessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await _messaging.getToken();

    if (token != null) {
      debugPrint('FCM TOKEN: $token');
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('NOTIFIKASI DITERIMA!');
      debugPrint('Judul: ${message.notification?.title}');
      debugPrint('Isi: ${message.notification?.body}');

      await LocalNotificationService.showNotification(
        title: message.notification?.title ?? 'Moodesk',
        body: message.notification?.body ?? 'Kamu memiliki notifikasi baru.',
      );
    });

   _messaging.onTokenRefresh.listen((newToken) async {
  debugPrint('FCM token diperbarui.');

  await AuthService.registerDeviceToken(newToken);
});
  }
}
