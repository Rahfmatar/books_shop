import 'package:flutter/material.dart';

import 'package:library_admin/features/auth/models/profile.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService api;
  final ValueChanged<String> onNameChanged;

  const ProfileScreen({super.key, required this.api, required this.onNameChanged});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  Profile? profile;
  bool busy = false;
  bool editing = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> loadProfile({bool save = false}) async {
    if (busy || (save && !form.currentState!.validate())) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = save
          ? await widget.api.updateProfile(name.text.trim(), phone.text.trim())
          : await widget.api.getProfile();
      if (!mounted) return;
      profile = result;
      editing = false;
      if (save) {
        widget.onNameChanged(result.name);
        message('تم حفظ التعديلات');
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      error = e.message;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget info(String label, String? value, IconData icon) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  Widget editForm() {
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: name,
            enabled: !busy,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'الاسم',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) =>
                v!.trim().isEmpty || v.trim().length > 100 ? 'أدخل اسماً من 1 إلى 100 حرف' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: phone,
            enabled: !busy,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              labelText: 'رقم الموبايل',
              prefixIcon: Icon(Icons.phone_android),
            ),
            validator: (v) =>
                v!.trim().isEmpty || v.trim().length > 20 ? 'أدخل رقم الموبايل' : null,
            onFieldSubmitted: (_) => loadProfile(save: true),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: busy ? null : () => loadProfile(save: true),
            child: Text(busy ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                    editing = false;
                    error = null;
                  }),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  Widget details(Profile user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        info('الاسم', user.name, Icons.person_outline),
        info('رقم الموبايل', user.phone, Icons.phone_android),
        info('العنوان', user.location, Icons.location_on_outlined),
        info('معلومات الدفع', user.paymentInfo, Icons.payment_outlined),
        info('تاريخ إنشاء الحساب', user.createdAt, Icons.calendar_today_outlined),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.edit_rounded),
          label: const Text('تعديل الملف الشخصي'),
          onPressed: busy
              ? null
              : () {
                  name.text = user.name;
                  phone.text = user.phone;
                  setState(() => editing = true);
                },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'بيانات الحساب',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
              Text('مشرف المكتبة', style: TextStyle(color: colors.primary)),
              const Divider(height: 32),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(error!, style: TextStyle(color: colors.error)),
                ),
              if (profile == null)
                busy
                    ? const Center(child: CircularProgressIndicator())
                    : FilledButton(onPressed: loadProfile, child: const Text('إعادة المحاولة'))
              else
                editing ? editForm() : details(profile!),
            ],
          ),
        ),
      ),
    );
  }
}
