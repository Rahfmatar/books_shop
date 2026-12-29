import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _themeKey = 'is_dark_mode';

  // الحالة الافتراضية فاتح، وفوراً بيقرأ القيمة المحفوظة بالجهاز
  ThemeCubit() : super(ThemeMode.light) {
    _loadTheme();
  }

  // قراءة الوضع المحفوظ أول ما يفتح التطبيق
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  // التبديل بين الفاتح والداكن مع الحفظ بذاكرة الجهاز
  Future<void> toggleTheme(bool isDark) async {
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }
}
