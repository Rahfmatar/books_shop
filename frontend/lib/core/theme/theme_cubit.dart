import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  // الحالة الافتراضية للتطبيق: الوضع الفاتح
  ThemeCubit() : super(ThemeMode.light);

  // دالة التبديل بين الفاتح والداكن
  void toggleTheme(bool isDark) {
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}
