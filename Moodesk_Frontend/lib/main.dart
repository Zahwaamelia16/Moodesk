
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'core/moodesk_controller.dart';
import 'services/firebase_messaging_service.dart';
import 'services/local_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await LocalNotificationService.initialize();
  await FirebaseMessagingService().initialize();

  runApp(MoodeskApp(controller: MoodeskController()));
}
