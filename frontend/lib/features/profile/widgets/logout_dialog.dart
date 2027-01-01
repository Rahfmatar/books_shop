import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/profile/cubit/profile_cubit.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(context: context, builder: (_) => const LogoutDialog());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("profile.logout".tr()),
      content: Text("profile.logout_confirm".tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("profile.no".tr()),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            context.read<ProfileCubit>().logout();
          },
          child: Text(
            "profile.yes".tr(),
            style: const TextStyle(
              color: Color(0xFFB3471E),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
