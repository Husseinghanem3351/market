import 'package:flutter_secure_storage/flutter_secure_storage.dart';


const storage = FlutterSecureStorage();

class SecureStorage {
  static Future<String?> readValue(String key) async {
    return await storage.read(key: key);
  }

  static Future<void> writeValue({
    required String key,
    required String value,
  }) async {
    await storage.write(key: key, value: value);
  }
}
