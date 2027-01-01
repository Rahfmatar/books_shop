import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/theme/theme_cubit.dart';
import 'package:frontend/features/profile/widgets/about_app_sheet.dart';
import 'package:frontend/features/profile/widgets/payment_info_sheet.dart';

class ProfileSettingsSection extends StatelessWidget {
  const ProfileSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.credit_card_outlined,
              color: Theme.of(context).primaryColor,
            ),
            title: Text("profile.payment".tr()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => PaymentInfoSheet.show(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.language,
              color: Theme.of(context).primaryColor,
            ),
            title: Text("profile.language".tr()),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Locale>(
                  value: context.locale,
                  icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                  isDense: true,
                  borderRadius: BorderRadius.circular(12),
                  items: const [
                    DropdownMenuItem(
                      value: Locale('ar'),
                      child: Text("العربية"),
                    ),
                    DropdownMenuItem(
                      value: Locale('en'),
                      child: Text("English"),
                    ),
                  ],
                  onChanged: (Locale? newLocale) {
                    if (newLocale != null) {
                      context.setLocale(newLocale);
                    }
                  },
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              Icons.dark_mode_outlined,
              color: Theme.of(context).primaryColor,
            ),
            title: Text("profile.dark_mode".tr()),
            value: context.watch<ThemeCubit>().state == ThemeMode.dark,
            onChanged: (val) {
              context.read<ThemeCubit>().toggleTheme(val);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: Theme.of(context).primaryColor,
            ),
            title: Text("profile.about".tr()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => AboutAppSheet.show(context),
          ),
        ],
      ),
    );
  }
}
