import 'package:flutter/material.dart';

import 'package:library_admin/features/auth/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final AuthService api;
  final VoidCallback onLogin;

  const LoginScreen({super.key, required this.api, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final phone = TextEditingController();
  final password = TextEditingController();
  final code = TextEditingController();

  bool verifying = false;
  bool busy = false;
  bool hidden = true;
  String? error;
  String? note;

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    code.dispose();
    super.dispose();
  }

  void showVerification(bool show, [String? message]) {
    password.clear();
    code.clear();
    setState(() {
      error = null;
      note = message;
      hidden = true;
      verifying = show;
    });
  }

  Future<void> submit({bool resend = false}) async {
    if (busy || (!resend && !form.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = note = null;
    });
    final number = phone.text.trim();
    try {
      if (resend) {
        await widget.api.resend(number);
        if (mounted) showVerification(true, 'تم إرسال رمز جديد إلى تيليغرام');
        return;
      }

      if (verifying) {
        await widget.api.verify(number, code.text.trim());
      } else {
        await widget.api.login(number, password.text);
      }
      if (mounted) widget.onLogin();
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.verify) {
        showVerification(true, e.message);
      } else {
        setState(() => error = e.message);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 430),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: colors.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.auto_stories_rounded, color: colors.primary, size: 32),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'لوحة تحكم المكتبة',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      verifying ? 'تفعيل الحساب' : 'تسجيل دخول المشرف',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    if (note != null || error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          error ?? note!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: error == null ? colors.primary : colors.error),
                        ),
                      ),
                    if (verifying)
                      TextFormField(
                        controller: code,
                        enabled: !busy,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => submit(),
                        decoration: const InputDecoration(
                          labelText: 'رمز التحقق',
                          prefixIcon: Icon(Icons.pin_outlined),
                        ),
                        validator: (v) => RegExp(r'^[0-9]{6}$').hasMatch(v!.trim())
                            ? null
                            : 'أدخل رمزاً من 6 أرقام',
                      )
                    else ...[
                      TextFormField(
                        key: const ValueKey('phone'),
                        controller: phone,
                        enabled: !busy,
                        textDirection: TextDirection.ltr,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'رقم الموبايل',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) =>
                            v!.trim().isEmpty || v.trim().length > 20 ? 'أدخل رقم الموبايل' : null,
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: password,
                        enabled: !busy,
                        obscureText: hidden,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: hidden ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                            icon: Icon(
                              hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(() => hidden = !hidden),
                          ),
                        ),
                        validator: (v) => v!.length < 6 ? '6 أحرف على الأقل' : null,
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: busy ? null : () => submit(),
                      child: busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(verifying ? 'تأكيد الرمز' : 'تسجيل الدخول'),
                    ),
                    if (verifying) ...[
                      TextButton(
                        onPressed: busy ? null : () => submit(resend: true),
                        child: const Text('إعادة إرسال الرمز'),
                      ),
                      TextButton(
                        onPressed: busy ? null : () => showVerification(false),
                        child: const Text('العودة لتسجيل الدخول'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
