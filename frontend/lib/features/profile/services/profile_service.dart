import 'package:dio/dio.dart';
import 'package:frontend/core/network/api.endpoints.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/dio_client.dart';
import '../models/user_model.dart';

class ProfileService {
  final Dio _dio = DioClient.getInstance();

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
    return UserModel.fromMap(userData);
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
      // حتى لو السيرفر طافي أو التوكن منتهي، بنمسح التوكن محلياً
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
