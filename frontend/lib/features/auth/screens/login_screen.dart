import 'package:flutter/material.dart';
import 'package:frontend/core/widgets/language_toggle_button.dart';

import '../../../core/theme/app_colors.dart';
import 'register_screen.dart';

import 'package:easy_localization/easy_localization.dart';

// هاد لكلاس مسؤل عن عرض صفحة تسجيل الدخول

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),

            child: Column(
              children: [
                // زر تغير اللغة
                Align(
                  alignment: Alignment.topLeft,
                  child: const LanguageToggleButton(),
                ),

                // لوغو التطبيق
                Container(
                  width: 90,
                  height: 90,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.cardBackground,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    size: 45,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 25),
                // اسم الصفحة (تسجيل الدخول)
                Text(
                  context.tr('auth.login_title'),
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  context.tr('auth.login_welcome'),
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 45),
                // اسم الحقل ( رقم الهاتف)

                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'auth.phone'.tr(),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  keyboardType: TextInputType.phone,
                  // textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    hintText: '09xxxxxxxx',
                    prefixIcon: Icon(Icons.phone_android),
                  ),
                ),

                const SizedBox(height: 35),
                // اسم حقل (كلمة السر)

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

                const SizedBox(height: 12),

                TextField(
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

                const SizedBox(height: 12),

                // زر ( هل نسيت كلمة المرور)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () {},
                    child: Text(
                      context.tr('auth.forgot_password'),
                      style: TextStyle(fontSize: 16, color: AppColors.primary),
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                // زر تسجيل الدخول
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: Text(
                      context.tr('auth.login_button'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    // جملة (ليس لديك حساب)
                    Text(
                      context.tr('auth.no_account'),
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    //زر (إنشاء حساب جديد)
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        context.tr('auth.create_account'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
