
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FirebaseMessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Meminta izin notifikasi
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Mengambil FCM token perangkat
    final token = await _messaging.getToken();

    if (token != null) {
      debugPrint('FCM TOKEN: $token');
    } else {
      debugPrint('FCM token belum tersedia.');
    }

    // Mendeteksi perubahan token
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      debugPrint('FCM TOKEN BARU: $newToken');
    });
  }
}
