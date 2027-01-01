import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/network/dio_client.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/theme/theme_cubit.dart';

import 'package:frontend/features/auth/cubit/auth_cubit.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/auth/repository/auth_repository.dart';
import 'package:frontend/features/auth/screens/splash_screen.dart';

import 'package:frontend/features/books/cubit/favorites_cubit.dart';
import 'package:frontend/features/books/cubit/home_cubit.dart';
import 'package:frontend/features/books/repository/books_repository.dart';
import 'package:frontend/features/books/repository/favorites_repository.dart';
<<<<<<< HEAD
=======
import 'package:frontend/features/books/screens/favorites_screen.dart';

>>>>>>> 4377f92 (Save latest local changes)
import 'package:frontend/features/cart_borrowing/cubit/cart_cubit.dart';
import 'package:frontend/features/cart_borrowing/services/cart_service.dart';
import 'package:frontend/features/profile/cubit/profile_cubit.dart';
import 'package:frontend/features/profile/services/profile_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider(
            create: (_) => BooksRepository(dio: DioClient.getInstance()),
          ),
          RepositoryProvider(
            create: (_) => FavoritesRepository(dio: DioClient.getInstance()),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => AuthCubit(
                authRepository: AuthRepository(dio: DioClient.getInstance()),
                authStorage: AuthStorage(),
              ),
            ),
            BlocProvider(
              create: (context) =>
                  HomeCubit(booksRepository: context.read<BooksRepository>())
                    ..loadHomeData(),
            ),
            BlocProvider(
              create: (context) => FavoritesCubit(
                favoritesRepository: context.read<FavoritesRepository>(),
              )..loadFavorites(),
            ),
            BlocProvider(
              create: (_) => ProfileCubit(ProfileService())..getProfile(),
            ),
            BlocProvider(
              create: (_) => CartCubit(
                cartService: CartService(),
                authStorage: AuthStorage(),
              ),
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
                seedColor: const Color(0xFFB3471E),
                brightness: Brightness.dark,
                primary: const Color(0xFFD46237),
                surface: const Color(0xFF332F2C),
              ),
              scaffoldBackgroundColor: const Color(0xFF262321),
              cardColor: const Color(0xFF332F2C),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF2C2826),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF2C2826),
                selectedItemColor: Color(0xFFD46237),
                unselectedItemColor: Colors.grey,
              ),
            ),

            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
