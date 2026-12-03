
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePreferenceService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _themeModeKey = 'moodesk_theme_mode';

  // Mengambil tema terakhir dari penyimpanan perangkat.
  static Future<String?> getThemeMode() async {
    return await _storage.read(key: _themeModeKey);
  }

  // Menyimpan tema terakhir ke penyimpanan perangkat.
  static Future<void> saveThemeMode(String mode) async {
    await _storage.write(
      key: _themeModeKey,
      value: mode,
    );
  }
}
