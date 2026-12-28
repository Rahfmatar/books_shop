import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:frontend/features/auth/cubit/auth_cubit.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/auth/repository/auth_repository.dart';

import 'package:frontend/features/books/cubit/home_cubit.dart';
import 'package:frontend/features/books/repository/books_repository.dart';
import 'package:frontend/features/books/screens/home_screen.dart';

import 'package:frontend/core/network/dio_client.dart';

import 'package:frontend/core/widgets/language_toggle_button.dart';

import 'core/theme/theme_cubit.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider(
            create: (_) => BooksRepository(
              dio: DioClient.getInstance(),
            ),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => AuthCubit(
                authRepository: AuthRepository(
                  dio: DioClient.getInstance(),
                ),
                authStorage: AuthStorage(),
              ),
            ),
            BlocProvider(
              create: (context) => HomeCubit(
                booksRepository: context.read<BooksRepository>(),
              )..loadHomeData(),
            ),
          ],
          child: const LibraryApp(),
        ),
      ),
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
            title: 'BORA',

            // Localization
            localizationsDelegates:
                context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,

            // Theme
            themeMode: themeMode,
            theme: AppTheme.lightTheme,

            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              primaryColor: const Color(0xFFB3471E),

              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFB3471E),
                brightness: Brightness.dark,
                primary: const Color(0xFFD46237),
                surface: const Color(0xFF332F2C),
              ),

              scaffoldBackgroundColor:
                  const Color(0xFF262321),

              cardColor: const Color(0xFF332F2C),

              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF2C2826),
                foregroundColor: Colors.white,
                elevation: 0,
              ),

              bottomNavigationBarTheme:
                  const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF2C2826),
                selectedItemColor: Color(0xFFD46237),
                unselectedItemColor: Colors.grey,
              ),
            ),

            home: const HomeScreen(),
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
        title: Text(context.tr('app_name')),
        actions: const [
          LanguageToggleButton(),
        ],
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
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}