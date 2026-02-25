import 'package:get_storage/get_storage.dart';

class StorageProvider {
  static final _box = GetStorage();

  static String? get token => _box.read('token');

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static Future<void> saveToken(String token) async {
    await _box.write('token', token);
  }

  static Future<void> clearToken() async {
    await _box.remove('token');
  }

  static Future<int> getUserID() async {
    return await _box.read("user_id");
  }
}
