import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:dio/dio.dart';

import '../repository/auth_repository.dart';
import 'auth_state.dart';

// هاد لكلاس مسؤول عن ادارة حالات المصادقة للعمليةو التحكم بالانتقال بين الحالات التحميل و النجاح و الخطأ
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final AuthStorage authStorage;

  AuthCubit({required this.authRepository, required this.authStorage})
    : super(const AuthInitial());

  // الانتقال إلى حالة التحميل
  void startLoading() {
    emit(const AuthLoading());
  }

  // الانتقال إلى حالة النجاح
  void success() {
    emit(const AuthSuccess());
  }

  // الانتقال إلى حالة الخطأ
  void error(String message) {
    emit(AuthError(message));
  }

  // إعادة الحالة إلى البداية
  void reset() {
    emit(const AuthInitial());
  }

  Future<void> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      startLoading();

      final response = await authRepository.register(
        name: name,
        phone: phone,
        password: password,
      );

      await authStorage.saveToken(response.data['token']);
      await _saveUserData(response.data);
      success();
    } on DioException catch (e) {
      debugPrint(
        'Register: ${e.type} ${e.response?.statusCode} ${e.response?.data}',
      );
      error(_registerErrorKey(e));
    } catch (e, s) {
      debugPrint('Register: $e\n$s');
      error('auth.unknown_error');
    }
  }

  String _registerErrorKey(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'auth.timeout';
      case DioExceptionType.connectionError:
        return 'auth.no_internet';
      default:
        break;
    }

    final status = e.response?.statusCode ?? 0;
    final data = e.response?.data;
    final errors = data is Map ? data['errors'] : null;

    if (status == 422 && errors is Map && errors['phone'] != null) {
      return 'auth.phone_already_used';
    }
    if (status >= 500) return 'auth.server_error';
    return 'auth.register_error';
  }

  Future<void> login({required String phone, required String password}) async {
    try {
      startLoading();

      final response = await authRepository.login(
        phone: phone,
        password: password,
      );

      await authStorage.saveToken(response.data['token']);
      await _saveUserData(response.data);
      success();
    } on DioException catch (e) {
      debugPrint('Login: ${e.type} ${e.response?.statusCode}');
      error(_loginErrorKey(e));
    } catch (e, s) {
      debugPrint('Login: $e\n$s');
      error('auth.unknown_error');
    }
  }

  String _loginErrorKey(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'auth.timeout';
      case DioExceptionType.connectionError:
        return 'auth.no_internet';
      default:
        break;
    }

    final status = e.response?.statusCode ?? 0;

    if (status == 401 || status == 422) return 'auth.login_error';
    if (status >= 500) return 'auth.server_error';
    return 'auth.unknown_error';
  }

  // حفظ رقم المستخدم واسمه بعد نجاح الدخول أو إنشاء الحساب
  Future<void> _saveUserData(dynamic data) async {
    if (data is! Map) return;

    final user = data['user'];
    if (user is Map) {
      final userId = int.tryParse(user['id']?.toString() ?? '');
      if (userId != null) {
        await authStorage.saveUserId(userId);
      }

      final userName = user['name'];
      if (userName != null) {
        await authStorage.saveUserName(userName.toString());
      }
    }
  }
}

// Future<void> register({
//   required String name,
//   required String phone,
//   required String password,
// }) async {
//   try {
//     startLoading();

//     final response = await authRepository.register(
//       name: name,
//       phone: phone,
//       password: password,
//     );

//     final token = response.data['token'];

//     await authStorage.saveToken(token);

//     success();
//   } catch (e) {
//     if (e is DioException) {
//       final statusCode = e.response?.statusCode;

//       if (statusCode == 422) {
//         final errors = e.response?.data['errors'];

//         if (errors != null && errors['phone'] != null) {
//           error(context.tr('auth.phone_already_used'));
//         } else {
//           error(context.tr('auth.register_error'));
//         }
//       } else {
//         error(context.tr('auth.register_error'));
//       }
//     } else {
//       error(context.tr('auth.unknown_error'));
//     }
//   }
// }
// // error('auth.phone_already_used');
// // error(context.tr('auth.register_error'));
