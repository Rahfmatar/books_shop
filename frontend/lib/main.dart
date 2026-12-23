import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:frontend/features/auth/cubit/auth_cubit.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/auth/screens/splash_screen.dart';

// import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

import 'package:frontend/core/network/dio_client.dart';
import 'package:frontend/features/auth/repository/auth_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: BlocProvider(
        create: (_) => AuthCubit(
          authRepository: AuthRepository(dio: DioClient.getInstance()),
          authStorage: AuthStorage(),
        ),
        child: const LibraryApp(),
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
      home: const SplashScreen(),
    );
  }
}

// class SetupTestScreen extends StatelessWidget {
//   const SetupTestScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('app_name'.tr())),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'cart.title'.tr(),
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'orders.status_preparing'.tr(),
//                       style: const TextStyle(color: AppColors.textSecondary),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 final nextLocale = context.locale.languageCode == 'ar'
//                     ? const Locale('en')
//                     : const Locale('ar');
//                 context.setLocale(nextLocale);
//               },
//               child: Text('common.change_language'.tr()),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
