import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/auth/screens/login_screen.dart';
import 'package:frontend/features/profile/cubit/profile_cubit.dart';
import 'package:frontend/features/profile/cubit/profile_state.dart';
import 'package:frontend/features/profile/widgets/logout_dialog.dart';
import 'package:frontend/features/profile/widgets/profile_info_card.dart';
import 'package:frontend/features/profile/widgets/profile_settings_section.dart';

class Profilepage extends StatefulWidget {
  const Profilepage({super.key});

  @override
  State<Profilepage> createState() => _ProfilepageState();
}

class _ProfilepageState extends State<Profilepage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileCubit>().getProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLogoutSuccess) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        } else if (state is ProfileError &&
            state.message != 'profile.load_error') {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message.tr()),
                backgroundColor: Colors.red,
              ),
            );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('nav.profile'.tr())),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  // 1. حالة التحميل أو الخروج
                  if (state is ProfileLoading ||
                      state is ProfileInitial ||
                      state is ProfileLogoutLoading ||
                      state is ProfileLogoutSuccess) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  // 2. حالة الخطأ (مع زر إعادة المحاولة)
                  if (state is ProfileError) {
                    return Card(
                      color: Theme.of(context).cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              state.message.tr(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                context.read<ProfileCubit>().getProfile();
                              },
                              child: Text("profile.retry".tr()),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // 3. حالة النجاح
                  if (state is ProfileSuccess) {
                    return ProfileInfoCard(user: state.user);
                  }

                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 16),
              const ProfileSettingsSection(),
              const SizedBox(height: 16),
              Card(
                color: Theme.of(context).cardColor,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFB3471E), width: 1.5),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => LogoutDialog.show(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.logout,
                          color: Color(0xFFB3471E),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "profile.logout".tr(),
                          style: const TextStyle(
                            color: Color(0xFFB3471E),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
