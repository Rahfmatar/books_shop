import 'package:dio/dio.dart';
import 'package:frontend/core/network/api.endpoints.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/dio_client.dart';
import '../models/user_model.dart';

class ProfileService {
  final Dio _dio = DioClient.getInstance();
  final AuthStorage _authStorage = AuthStorage();

  Future<UserModel> getProfile() async {
    final response = await _dio.get(ApiEndpoints.profileInfo);
    final userData = response.data['data'];
    return UserModel.fromMap(userData);
  }

  Future<UserModel> updateProfile({String? name, String? phone}) async {
    final Map<String, dynamic> body = {};

    if (name != null && name.trim().isNotEmpty) {
      body['name'] = name.trim();
    }
    if (phone != null && phone.trim().isNotEmpty) {
      body['phone'] = phone.trim();
    }

    final response = await _dio.put(ApiEndpoints.updateProfile, data: body);
    final userData = response.data['data'];
    final updatedUser = UserModel.fromMap(userData);

    // تحديث الاسم المحفوظ محلياً ليضل متطابق مع الصفحة الرئيسية
    if (updatedUser.name.isNotEmpty) {
      await _authStorage.saveUserName(updatedUser.name);
    }

    return updatedUser;
  }

  Future<void> logout() async {
    await _dio.post(ApiEndpoints.logout);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await _authStorage.removeUserId();
    await _authStorage.removeUserName();
  }
}
