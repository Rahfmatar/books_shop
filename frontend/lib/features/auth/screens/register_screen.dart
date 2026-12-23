import 'package:flutter/material.dart';
import 'package:frontend/core/widgets/language_toggle_button.dart';

import '../../../core/theme/app_colors.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

// هاد لكلاس مسؤول عن عرض واجهة إنشاء حساب جديد
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  void _register() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty &&
        phone.isEmpty &&
        password.isEmpty &&
        confirmPassword.isEmpty) {
      context.read<AuthCubit>().error(context.tr('auth.no_input'));
      return;
    }

    if (name.isEmpty) {
      context.read<AuthCubit>().error(context.tr('auth.no_full_name'));
      return;
    }

    if (name.length > 100) {
      context.read<AuthCubit>().error(context.tr('auth.name_too_long'));
      return;
    }

    if (phone.isEmpty) {
      context.read<AuthCubit>().error(context.tr('auth.no_phone'));
      return;
    }

    if (phone.length > 20) {
      context.read<AuthCubit>().error(context.tr('auth.phone_too_long'));
      return;
    }

    if (password.isEmpty) {
      context.read<AuthCubit>().error(context.tr('auth.no_password'));
      return;
    }

    if (password.length < 6) {
      context.read<AuthCubit>().error(context.tr('auth.password_min_length'));
      return;
    }

    if (confirmPassword.isEmpty) {
      context.read<AuthCubit>().error(context.tr('auth.no_confirm_password'));
      return;
    }

    // التأكد من تطابق كلمتي المرور
    if (password != confirmPassword) {
      context.read<AuthCubit>().error(context.tr('auth.same_password'));
      return;
    }

    await context.read<AuthCubit>().register(
      name: name,
      phone: phone,
      password: password,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.tr('auth.successful_created_account'),
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }

        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message.tr(),
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SizedBox(
                      height: 48,
                      child: Stack(
                        children: [
                          // زر  تغيير اللغة
                          Positioned(
                            left: 0,
                            child: const LanguageToggleButton(),
                          ),

                          // زر الرجوع
                          Positioned(
                            right: 0,
                            child: IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.arrow_back),
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),
                    // لوغو التطبيق
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: AppColors.cardBackground,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 42,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 25),
                    // اسم الصفحة (إنشاء حساب جديد)

                    Text(
                      context.tr('auth.create_account'),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),
                    // جملة وصف تحت اسم إنشاء حساب جديد
                    Text(
                      context.tr('auth.register_description'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 40),
                    // الاسم الكامل
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.tr('auth.full_name'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      decoration: InputDecoration(
                        hintText: context.tr('auth.name_hint'),
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // رقم الموبايل
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.tr('auth.phone'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      // textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        hintText: '09xxxxxxxx',
                        prefixIcon: Icon(Icons.phone_android),
                      ),
                    ),

                    const SizedBox(height: 25),
                    // كلمة المرور
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.tr('auth.password'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.tr('auth.confirm_password'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: !_isConfirmPasswordVisible,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                    // زر إنشاء الحساب
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _register,
                        child: isLoading
                            ? const SizedBox(
                                width: 25,
                                height: 25,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                context.tr('auth.register_button'),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    // جملة (لديك حساب بالفعل)
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        Text(
                          context.tr('auth.have_account'),

                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        // زر تسجيل الدخول
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            context.tr('auth.login_button'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 65),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
