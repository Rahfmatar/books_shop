import 'package:dio/dio.dart';

class AuthRepository {
  final Dio dio;

  AuthRepository({required this.dio});

  // إنشاء حساب جديد
  Future<Response> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final response = await dio.post(
      '/register',
      data: {'name': name, 'phone': phone, 'password': password},
    );

    return response;
  }

  // تسجيل الدخول
  Future<Response> login({
    required String phone,
    required String password,
  }) async {
    final response = await dio.post(
      '/login',
      data: {'phone': phone, 'password': password},
    );

    return response;
  }
}
