import 'package:flutter/material.dart';

import 'app.dart';
import 'core/moodesk_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MoodeskApp(controller: MoodeskController()));
}
