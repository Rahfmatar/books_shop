import 'package:dio/dio.dart';
import 'package:web/web.dart' as web;

import 'package:library_admin/features/auth/models/profile.dart';

class ApiError implements Exception {
  final String message;
  final bool expired;
  final bool verify;

  ApiError(this.message, {this.expired = false, this.verify = false});
}

class AuthService {
  final _dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment('API_URL', defaultValue: 'http://127.0.0.1:8000/api'),
      headers: {'Accept': 'application/json'},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static const _key = 'library_admin_token';
  String? _token;
  String adminName = '';

  void Function()? onSessionExpired;

  Future<T> request<T>(
    String path, {
    String method = 'POST',
    Map? data,
    Map<String, dynamic>? query,
  }) async {
    final session = _token;
    try {
      final result = await _dio.request(
        path,
        data: data,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {if (_token != null) 'Authorization': 'Bearer $_token'},
        ),
      );
      if (result.data is! T) throw ApiError('استجابة غير متوقعة من الخادم');
      return result.data as T;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      if (status == null) throw ApiError('تعذر الاتصال بالخادم، حاول مرة أخرى');
      if (session != null && session == _token && (status == 401 || status == 403)) {
        clearSession();
        onSessionExpired?.call();
        throw ApiError('انتهت الجلسة، سجل دخولك من جديد', expired: true);
      }
      if (status == 429) throw ApiError('انتظر قليلاً ثم حاول مرة أخرى');
      if (path == '/categories' || path == '/admin/add-category') {
        if (status == 422) throw ApiError('تحقق من الاسم، قد يكون التصنيف موجوداً');
        throw ApiError('حدث خطأ');
      }
      if (path.startsWith('/admin/books') || path.startsWith('/details/')) {
        if (status == 404) throw ApiError('لم يعد الكتاب موجوداً، حدّث القائمة');
        if (status == 409) throw ApiError('لا يمكن حذف هذا الكتاب لارتباطه بطلب أو سجل آخر');
        if (status == 422) throw ApiError('تحقق من بيانات الكتاب والتصنيف المحدد');
        throw ApiError('تعذر إتمام طلب الكتب، حاول مجدداً');
      }
      if (body is Map && body['requires_verification'] == true) {
        throw ApiError(
          body['otp_sent'] == true
              ? 'أدخل الرمز المرسل إلى تيليغرام لتفعيل حسابك'
              : 'تعذر إرسال الرمز. تأكد من ربط حسابك بتيليغرام ثم حاول مجدداً',
          verify: path == '/login',
        );
      }
      if (status == 401 || status == 422) {
        if (path == '/login') throw ApiError('رقم الموبايل أو كلمة المرور غير صحيحة');
        if (path == '/profile') throw ApiError('راجع الاسم ورقم الموبايل، قد يكون الرقم مستخدماً');
        throw ApiError('رمز التحقق غير صحيح أو منتهي الصلاحية');
      }
      throw ApiError('تعذر إتمام الطلب، حاول لاحقاً');
    }
  }

  Future<void> login(String phone, String password) async {
    final result = await request<Map>('/login', data: {'phone': phone, 'password': password});
    await _startSession(result);
  }

  Future<void> verify(String phone, String code) async {
    final result = await request<Map>('/verify-register-otp', data: {'phone': phone, 'code': code});
    await _startSession(result);
  }

  Future<void> _startSession(Map result) async {
    final token = result['token'];
    if (token is! String || token.isEmpty) throw ApiError('لم يتم تسجيل الدخول');
    _token = token;
    await _checkAdmin(result['user']);
    web.window.localStorage.setItem(_key, token);
  }

  Future<void> _checkAdmin(dynamic user) async {
    if (user is Map && user['role'] == 'admin') {
      adminName = user['name'] ?? 'المشرف';
      return;
    }
    await logout();
    throw ApiError('هذه اللوحة مخصصة للمشرفين فقط', expired: true);
  }

  Future<bool> restore() async {
    _token = web.window.localStorage.getItem(_key);
    if (_token == null) return false;
    final user = await request<Map>('/user', method: 'GET');
    await _checkAdmin(user);
    return true;
  }

  void clearSession() {
    if (web.window.localStorage.getItem(_key) == _token) {
      web.window.localStorage.removeItem(_key);
    }
    _token = null;
    adminName = '';
  }

  Future<void> logout() async {
    try {
      if (_token != null) await request<Map>('/logout');
    } finally {
      clearSession();
    }
  }

  Future<void> resend(String phone) async {
    await request<Map>('/resend-otp', data: {'phone': phone, 'type': 'register'});
  }

  Future<Profile> getProfile() async {
    final result = await request<Map>('/profileInfo', method: 'GET');
    return _profile(result);
  }

  Future<Profile> updateProfile(String name, String phone) async {
    final result = await request<Map>(
      '/profile',
      method: 'PUT',
      data: {'name': name, 'phone': phone},
    );
    return _profile(result);
  }

  Profile _profile(Map result) {
    final data = result['data'];
    if (data is! Map || data['name'] is! String || data['phone'] is! String) {
      throw ApiError('تعذر قراءة بيانات الملف الشخصي');
    }
    return Profile.fromJson(data);
  }
}
