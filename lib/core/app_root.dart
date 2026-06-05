import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// تأكدي من صحة هذه المسارات بناءً على مجلداتك
import 'theme/app_theme.dart'; 
import '../features/app_entry/screen/splash_screen.dart'; 

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'درپي - Darbi',
          debugShowCheckedModeBanner: false,
          
          // دعم اللغة العربية والاتجاه من اليمين لليسار
          locale: const Locale('ar', 'LY'),
          supportedLocales: const [Locale('ar', 'LY')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system, 
          
          home: const SplashScreen(),
        );
      },
    );
  }
}