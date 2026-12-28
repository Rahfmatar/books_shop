import 'package:equatable/equatable.dart';

// هاد لكلاس مسؤل عن تعريف الحالات للمصادق مثل تسجيل الدخول وانشاء الحساب
//  و يحدد الحالة الحالية للعملية
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// الحالة الابتدائية
class AuthInitial extends AuthState {
  const AuthInitial();
}

// حالة التحميل
class AuthLoading extends AuthState {
  const AuthLoading();
}

// حالة نجاح العملية
class AuthSuccess extends AuthState {
  const AuthSuccess();
}

// حالة حدوث خطأ
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
