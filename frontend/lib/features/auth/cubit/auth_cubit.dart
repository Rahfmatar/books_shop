import 'package:easy_localization/easy_localization.dart' as context;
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

      final token = response.data['token'];

      await authStorage.saveToken(token);

      success();
    } catch (e) {
      error(context.tr('auth.register_error'));
    }
  }

  Future<void> login({required String phone, required String password}) async {
    try {
      startLoading();

      final response = await authRepository.login(
        phone: phone,
        password: password,
      );

      final token = response.data['token'];

      await authStorage.saveToken(token);

      success();
    } catch (e) {
      error(context.tr('auth.login_error'));
    }
  }
}
