
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _tokenKey = 'access_token';

  // Menyimpan JWT
  static Future<void> saveToken(String token) async {
    await _storage.write(
      key: _tokenKey,
      value: token,
    );

    // DEBUG SEMENTARA
    print('JWT TOKEN: $token');
  }

  // Mengambil JWT
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Mengecek apakah JWT tersimpan
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Menghapus JWT saat logout
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
