import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  //   token حفظ
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // token جلب
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // // حذف Token عند تسجيل الخروج
  // Future<void> removeToken() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.remove('token');
  // }
}
