import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextButton.icon(
        style: TextButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(30),
          ),
        ),

        onPressed: () async {
          final nextLocale = isArabic ? const Locale('en') : const Locale('ar');
          await context.setLocale(nextLocale);
        },
        icon: const Icon(Icons.language, size: 20),
        label: Text(
          isArabic ? 'EN' : 'عربي',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
