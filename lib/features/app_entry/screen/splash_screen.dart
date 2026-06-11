import 'dart:async';
import 'package:darpi/features/auth/screens/login_screen.dart';
import 'package:darpi/features/driver/driver_registration/screens/driver_pending_screen.dart';
import 'package:darpi/features/driver/screen/home_screen.dart';
import 'package:darpi/features/parent/screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/storage_service.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _controller.forward();

    // بعد 3 ثواني نتحقق هل المستخدم مسجل دخول
    Timer(const Duration(seconds: 3), () => _checkLoginStatus());
  }

  Future<void> _checkLoginStatus() async {
    // تأكد إن الشاشة لسا موجودة
    if (!mounted) return;

    final isLoggedIn = await StorageService.isLoggedIn();

    if (!mounted) return;

    if (isLoggedIn) {
      final roleId = await StorageService.getRoleId();
      final status = await StorageService.getUserStatus(); // جلب الحالة

      if (!mounted) return;

      if (roleId == 4) {
        // 🏎️ منطق السائق الذكي
        if (status == 'pending') {
          // سائق في انتظار موافقة الإدارة
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DriverPendingScreen()),
          );
        } else {
          // سائق مقبول وجاهز للعمل
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
          );
        }
      } else {
        // 👪 ولي أمر
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ParentHomeScreen()),
        );
      }
    } else {
      // ما سجل دخول — اختيار الدور أو اللوكن مباشرة
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                isDarkMode
                    ? 'assets/images/dark_logo.png'
                    : 'assets/images/ligth_logo.png',
                width: 350.w,
              ),
              SizedBox(height: 24.h),
              CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}