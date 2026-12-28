import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/widgets/language_toggle_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/theme_cubit.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: const LibraryApp(),
    ),
  );
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'app_name'.tr(),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            themeMode: themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              primaryColor: const Color(0xFFB3471E),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFB3471E), // هي بتشيل النهدي نهائياً!
                brightness: Brightness.dark,
                primary: const Color(
                  0xFFD46237,
                ), // قرمزي أفتح شوي ليكون واضح عالغامق
                surface: const Color(0xFF332F2C), // لون الكاردات
              ),
              scaffoldBackgroundColor: const Color(
                0xFF262321,
              ), // رمادي داكن دافي مو أسود
              cardColor: const Color(0xFF332F2C), // كاردات أفتح بدرجة لتبرز
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF2C2826), // أب بار متناسق مو أسود
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF2C2826),
                selectedItemColor: Color(0xFFD46237), // قرمزي بدل النهدي
                unselectedItemColor: Colors.grey,
              ),
            ),
            home: MainScreen(),
          );
        },
      ),
    );
  }
}

class SetupTestScreen extends StatelessWidget {
  const SetupTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // title: Text('app_name'.tr()),
        title: Text(context.tr('app_name')),
        actions: const [LanguageToggleButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'cart.title'.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'orders.status_preparing'.tr(),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // ElevatedButton(
            //   onPressed: () {
            //     final nextLocale = context.locale.languageCode == 'ar'
            //         ? const Locale('en')
            //         : const Locale('ar');
            //     context.setLocale(nextLocale);
            //   },
            //   child: Text('common.change_language'.tr()),
            // ),
          ],
        ),
      ),
    );
  }
}
