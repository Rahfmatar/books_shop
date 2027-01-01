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

  // حفظ وجلب وحذف user_id (للطلبات والسلة)
  Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', userId);
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<void> removeUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
  }

  // حفظ وجلب وحذف user_name (للعرض الفوري بالهوم)
  Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  Future<void> removeUserName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
  }
  // // حذف Token عند تسجيل الخروج
  // Future<void> removeToken() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.remove('token');
  // }
}
