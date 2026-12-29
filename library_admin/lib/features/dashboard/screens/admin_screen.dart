import 'package:flutter/material.dart';
import 'package:library_admin/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';
import 'package:library_admin/features/book/screens/books_screen.dart';
import 'package:library_admin/features/category/screens/categories_screen.dart';
import 'package:library_admin/features/dashboard/screens/dashboard_screen.dart';
import 'package:library_admin/features/auth/screens/profile_screen.dart';

class AdminScreen extends StatefulWidget {
  final AuthService api;
  final VoidCallback onLogout;

  const AdminScreen({super.key, required this.api, required this.onLogout});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const titles = ['لوحة التحكم', 'إدارة الكتب', 'التصنيفات', 'الملف الشخصي'];
  static const icons = [Icons.dashboard_rounded, Icons.menu_book_rounded, Icons.category_rounded];
  int page = 0;
  bool loggingOut = false;

  @override
  void initState() {
    super.initState();
    widget.api.onSessionExpired = () {
      if (!mounted || loggingOut) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('انتهت الجلسة، سجل دخولك من جديد')));
      widget.onLogout();
    };
  }

  @override
  void dispose() {
    widget.api.onSessionExpired = null;
    super.dispose();
  }

  Future<void> logout() async {
    setState(() => loggingOut = true);
    try {
      await widget.api.logout();
    } on ApiError catch (e) {
      if (mounted && !e.expired) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم تسجيل الخروج محلياً فقط')));
      }
    } finally {
      if (mounted) widget.onLogout();
    }
  }

  Widget sidebar(bool wide) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            const SizedBox(
              height: 76,
              child: Row(
                children: [
                  SizedBox(width: 8),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.cardBackground,
                    child: Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 25),
                  ),
                  SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BORA',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'إدارة المكتبة',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 20),
            for (int i = 0; i < icons.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: Icon(icons[i]),
                  title: Text(titles[i]),
                  selected: page == i,
                  selectedTileColor: AppColors.primary,
                  selectedColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onTap: () {
                    if (!wide) Navigator.pop(context);
                    setState(() => page = i);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> accountItem(String value, String label, IconData icon) {
    final logoutItem = value == 'logout';
    final color = logoutItem ? AppColors.danger : AppColors.textPrimary;
    return PopupMenuItem(
      value: value,
      padding: EdgeInsets.zero,
      child: Ink(
        color: logoutItem ? AppColors.dangerBackground : AppColors.background,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget profileMenu(bool wide) {
    return PopupMenuButton<String>(
      tooltip: 'حساب المشرف',
      position: PopupMenuPosition.under,
      onSelected: (value) {
        if (value == 'profile') {
          setState(() => page = 3);
        } else {
          logout();
        }
      },
      elevation: 5,
      shadowColor: AppColors.textPrimary.withValues(alpha: 0.28),
      offset: const Offset(0, 10),
      clipBehavior: Clip.antiAlias,
      menuPadding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 200),
      itemBuilder: (_) => [
        accountItem('profile', 'الملف الشخصي', Icons.person_outline),
        accountItem('logout', 'تسجيل الخروج', Icons.logout_rounded),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.cardBackground,
              child: Icon(Icons.person, color: AppColors.textSecondary, size: 24),
            ),
            if (wide) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: Text(widget.api.adminName, overflow: TextOverflow.ellipsis),
              ),
            ],
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
      ),
    );
  }

  Widget content() {
    if (page == 3) {
      return ProfileScreen(
        api: widget.api,
        onNameChanged: (name) => setState(() => widget.api.adminName = name),
      );
    }
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        if (page != 2 && state.loading) return const Center(child: CircularProgressIndicator());
        if (page != 2 && state.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.error!),
                TextButton(
                  onPressed: context.read<CatalogCubit>().load,
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }
        return SingleChildScrollView(
          key: ValueKey(page),
          padding: EdgeInsets.all(MediaQuery.sizeOf(context).width > 800 ? 28 : 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1150),
              child: switch (page) {
                0 => DashboardScreen(books: state.books, onBooks: () => setState(() => page = 1)),
                1 => BooksScreen(books: state.books),
                _ => CategoriesScreen(state: state),
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (loggingOut) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return BlocProvider(
      create: (_) => CatalogCubit(widget.api)..load(),
      child: Row(
        children: [
          if (wide) SizedBox(width: 218, child: sidebar(true)),
          if (wide) const VerticalDivider(width: 1),
          Expanded(
            child: Scaffold(
              drawer: wide ? null : Drawer(child: sidebar(false)),
              appBar: AppBar(
                toolbarHeight: 76,
                leading: wide
                    ? null
                    : Builder(
                        builder: (context) => IconButton(
                          tooltip: 'فتح القائمة',
                          onPressed: () => Scaffold.of(context).openDrawer(),
                          icon: const Icon(Icons.menu_rounded),
                        ),
                      ),
                titleSpacing: wide ? 28 : 0,
                title: Text(
                  titles[page],
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                actions: [profileMenu(wide)],
              ),
              body: content(),
            ),
          ),
        ],
      ),
    );
  }
}
