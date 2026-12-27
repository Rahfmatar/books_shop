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

import 'core/theme/app_theme.dart';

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BORA',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
