import 'package:flutter/material.dart';

import 'package:library_admin/core/theme/app_theme.dart';
import 'package:library_admin/features/auth/screens/login_screen.dart';
import 'package:library_admin/features/dashboard/screens/admin_screen.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';

void main() => runApp(const AdminApp());

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  final api = AuthService();
  bool checking = true;
  bool signedIn = false;
  String? error;

  @override
  void initState() {
    super.initState();
    restoreSession();
  }

  Future<void> restoreSession() async {
    setState(() {
      checking = true;
      error = null;
    });
    try {
      signedIn = await api.restore();
    } on ApiError catch (e) {
      if (!e.expired) error = e.message;
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  Widget home() {
    if (checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error!),
              const SizedBox(height: 16),
              FilledButton(onPressed: restoreSession, child: const Text('إعادة المحاولة')),
              TextButton(
                onPressed: () {
                  api.clearSession();
                  setState(() => error = null);
                },
                child: const Text('العودة لتسجيل الدخول'),
              ),
            ],
          ),
        ),
      );
    }
    if (signedIn) {
      return AdminScreen(api: api, onLogout: () => setState(() => signedIn = false));
    }
    return LoginScreen(api: api, onLogin: () => setState(() => signedIn = true));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BORA | لوحة تحكم المكتبة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: home(),
    );
  }
}
