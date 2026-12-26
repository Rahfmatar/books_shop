import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/theme/theme_cubit.dart';
import 'package:frontend/core/widgets/language_toggle_button.dart';
import 'package:frontend/features/profile/models/user_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Profilepage extends StatefulWidget {
  const Profilepage({super.key});

  @override
  State<Profilepage> createState() => _ProfilepageState();
}

UserModel user = UserModel(
  id: 5,
  name: "shourook ALnajjar",
  phone: "+963 000000000",
  location: "دمشق - المزة",
  role: "users",
);

class _ProfilepageState extends State<Profilepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('nav.profile'.tr()),
        // actions: const [LanguageToggleButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Theme.of(context).cardColor,
              surfaceTintColor: Colors.transparent,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.phone_outlined,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text("${"profile.phone".tr()} : ${user.phone}"),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "${"profile.address".tr()} : ${user.location ?? ''}",
                                ),
                              ],
                            ),
                          ],
                        ),
                        // IconButton(
                        //   onPressed: () {},
                        //   icon: const Icon(Icons.edit_outlined),
                        //   color: Colors.grey,
                        //   iconSize: 22,
                        // ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () {
                        // فتح صفحة أو شيت تعديل الحساب
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFB3471E)
                            .withOpacity(0.1),
                        foregroundColor: const Color(0xFFB3471E),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(
                        "profile.edit".tr(), // أو "تعديل الحساب"
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).cardColor,
              surfaceTintColor: Colors.transparent,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.credit_card_outlined,
                      color: Theme.of(context).primaryColor,
                    ),
                    title: Text("profile.payment".tr()),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.language,
                      color: Theme.of(context).primaryColor,
                    ),
                    title: Text("profile.language".tr()),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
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
                    // قراءة الحالة الحالية من الـ Cubit
                    value: context.watch<ThemeCubit>().state == ThemeMode.dark,
                    onChanged: (val) {
                      // إرسال الأمر للـ Cubit ليغيّر الثيم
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
                    onTap: () => _showAboutSheet(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).cardColor,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(
                  color: Color(0xFFB3471E), // إطار باللون القرمزي
                  width: 1.5,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  // كود تسجيل الخروج هون
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.logout,
                        color: Color(0xFFB3471E), // أو Colors.red.shade700
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "profile.logout".tr(),
                        style: const TextStyle(
                          color: Color(0xFFB3471E), // أو Colors.red.shade700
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
    );
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.white, // نفس خلفية السبلاش
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // الهيدر وزر الإغلاق X
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "profile.about".tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 16),

                // الشعار
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB3471E),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF2B2118),
                      width: 4,
                    ),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    size: 46,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  "BORA",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2B2118),
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  "About.subtitle".tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2B2118),
                  ),
                ),
                const SizedBox(height: 10),

                // الشرح القصير
                Text(
                  "About.description".tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B5E53),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "v1.0.0",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                // 1. بطاقة المعيدين (إشراف)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F6F2), // اللون لازم يكون هون بس
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE6DDD5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB3471E),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "بإشراف",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "م. كنان البصيري  •  م. جيزيل الظواهرة",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2B2118),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. قسم فريق التطوير (باستخدام Wrap)
                const Row(
                  children: [
                    Expanded(
                      child: Divider(color: Color(0xFFE6DDD5), thickness: 1),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.groups_outlined,
                            size: 18,
                            color: Color(0xFF2B2118),
                          ),
                          SizedBox(width: 6),
                          Text(
                            "فريق التطوير",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF2B2118),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Color(0xFFE6DDD5), thickness: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8, // المسافة الأفقية بين البطاقات
                  runSpacing: 8, // المسافة العمودية بين الأسطر
                  alignment: WrapAlignment.center,
                  children: [
                    _buildTeamChip("رهف رئيف مطر"),
                    _buildTeamChip("ميلاد فادي السائغ"),
                    _buildTeamChip("شروق عمر النجار"),
                    _buildTeamChip("مرام ابراهيم العلي"),
                    _buildTeamChip("نسمة كميل الكفيري"),
                  ],
                ),
                const SizedBox(height: 20),
                // سطر جامعة دمشق بالأسفل
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.menu_book_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "About.footer".tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B5E53),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTeamChip(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFB3471E).withOpacity(0.1), // قرميدي فاتح جداً
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB3471E).withOpacity(0.3)),
      ),
      child: Text(
        name,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFFB3471E),
        ),
      ),
    );
  }
}
