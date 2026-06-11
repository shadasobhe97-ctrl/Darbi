import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_theme.dart'; // 💡 تأكد من مسار ملف الـ AppTheme عندك لو اعترض عليه
import 'package:darpi/core/utils/storage_service.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  // 1️⃣ الـ Constructor يبدأ بوضع افتراضي (لايت مودي) عشان ما يضربش إيرور الـ Future
  ThemeCubit()
      : super(ThemeState(
          themeData: AppTheme.lightTheme,
          isDarkMode: false,
        )) {
    // 🔄 أول ما يشتغل الكيوبت، نستدعو دالة تقرأ الثيم المحفوظ من الذاكرة وتطبقه تلقائياً
    _loadThemeFromStorage();
  }

  // 📥 دالة داخلية لقراءة الثيم المحفوظ عند فتح التطبيق باستخدام الـ await بكل أمان
  void _loadThemeFromStorage() async {
    final bool isDark = await StorageService.getThemeMode();
    emit(ThemeState(
      themeData: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
      isDarkMode: isDark,
    ));
  }

  // 🔄 الدالة المسؤولة عن تبديل المظهر وحفظه عند ضغط الزر في الديالوج
  void toggleTheme() async {
    final bool newIsDarkMode = !state.isDarkMode;
    
    // حفظ القيمة الجديدة في الـ Storage (تستغرق وقتاً لأنها Future)
    await StorageService.saveThemeMode(newIsDarkMode);
    
    // تحديث الستيت فوراً ليتغير لون التطبيق والديالوج في نفس اللحظة
    emit(ThemeState(
      themeData: newIsDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
      isDarkMode: newIsDarkMode,
    ));
  }
}