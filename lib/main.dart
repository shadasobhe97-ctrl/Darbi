import 'package:darpi/core/theme/theme_cubit.dart';
import 'package:darpi/features/app_entry/screen/splash_screen.dart';
import 'package:darpi/features/auth/cubit/logout_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


void main() async {
  // التأكد من تهيئة الإضافات قبل تشغيل التطبيق
  WidgetsFlutterBinding.ensureInitialized();
  
  
  runApp(const DarpiApp());
}

class DarpiApp extends StatelessWidget {
  const DarpiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // 🌗 توفير كيوبت الثيم بكامل التطبيق
        BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
        // 🚪 توفير كيوبت تسجيل الخروج بكامل التطبيق
        BlocProvider<LogoutCubit>(create: (context) => LogoutCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          // إعداد ScreenUtil لضمان تناسق الأحجام
          return ScreenUtilInit(
            designSize: const Size(375, 812), // المقاس القياسي للتصميم متعكم
            minTextAdapt: true,
            splitScreenMode: true,
            // 💡 استخدام (_) يمنع تضارب الـ context ويطرد الإيرور الأحمر
            builder: (_, child) {
              return MaterialApp(
                title: 'دربي - Darbi',
                debugShowCheckedModeBanner: false,

                // --- 🌟 تطبيق الثيم ديناميكياً من الكيوبت حالياً ---
                theme: themeState.themeData, 

                // --- إعدادات اللغة العربية والـ RTL الثابتة لمشروعكم ---
                locale: const Locale('ar', 'LY'), // لغة ليبية
                supportedLocales: const [
                  Locale('ar', 'LY'),
                ],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],

                home: const SplashScreen(), // بداية من شاشة السبلاش للتوجيه الصح
              );
            },
          );
        },
      ),
    );
  }
}