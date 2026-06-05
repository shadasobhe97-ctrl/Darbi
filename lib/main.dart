import 'package:darpi/features/app_entry/screen/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ملاحظة: تأكدي من تعديل هذه المسارات لتطابق مجلدات مشروعك (darpi)
import 'core/theme/app_colors.dart';
import 'core/theme/text_styles.dart';
import 'features/app_entry/screen/role_selection_screen.dart'; 
import 'features/auth/login/login_screen.dart';

void main() async {
  // التأكد من تهيئة الإضافات قبل تشغيل التطبيق
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DarpiApp());
}

class DarpiApp extends StatelessWidget {
  const DarpiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // إعداد ScreenUtil لضمان تناسق الأحجام على كل الشاشات
    return ScreenUtilInit(
      designSize: const Size(375, 812), // المقاس القياسي للتصميم
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'دربي - Darbi',
          debugShowCheckedModeBanner: false,

          // --- إعدادات اللغة العربية والـ RTL ---
          locale: const Locale('ar', 'LY'), // لغة ليبية
          supportedLocales: const [
            Locale('ar', 'LY'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // --- إعدادات الثيم ---
          theme: ThemeData(
            primaryColor: AppColors.lightPrimary,
            scaffoldBackgroundColor: AppColors.lightBackground,
            fontFamily: 'Tajawal', // تأكدي من إضافة الخط في pubspec.yaml
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            primaryColor: AppColors.darkPrimary,
            scaffoldBackgroundColor: AppColors.darkBackground,
            fontFamily: 'Tajawal',
            brightness: Brightness.dark,
          ),
          themeMode: ThemeMode.system, // يتغير حسب إعدادات الجهاز

          // الصفحة اللي يبدأ منها التطبيق (تقدري تخليها SplashScreen لو جاهزة)
          home: const SplashScreen(), 
        );
      },
    );
  }
}