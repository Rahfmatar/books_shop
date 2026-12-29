import 'package:flutter/material.dart';
import 'package:frontend/core/widgets/main_screen.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/auth/screens/login_screen.dart';

import '../../../core/theme/app_colors.dart';

import 'package:easy_localization/easy_localization.dart';

// هاد لكلاس مسؤول عن عرض شاشة البداية بيطلع اول مايفتح التطبيق وبيتحقق من حالة تسجيل الدخول

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final token = await AuthStorage().getToken();

    await Future.delayed(const Duration(seconds: 1));

    if (token != null && token.isNotEmpty) {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const Spacer(flex: 1),

              // لوغو الكتاب
              Container(
                width: 220,
                height: 220,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.textPrimary, width: 9),
                ),
                child: const Center(
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 105,
                    color: AppColors.background,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // اسم التطبيق
              const Text(
                'BORA',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'auth.splash_title'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'auth.splash_description'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
              ),

              const Spacer(flex: 2),

              // دائرة التحميل
              SizedBox(
                width: 58,
                height: 58,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // رسالة تحت اشارة التحميل
              Text(
                'auth.checking_account'.tr(),
                style: TextStyle(fontSize: 17, color: AppColors.textSecondary),
              ),

              const Spacer(flex: 2),

              // الجزء السفلي من الصفحة
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 23,
                    color: AppColors.border,
                  ),
                  SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'auth.footer'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
