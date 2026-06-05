import 'dart:async';
import 'package:darpi/features/auth/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/storage_service.dart';
import 'role_selection_screen.dart';
// لما تنشئي الشاشتين هاديتين حذفي الـ // من قدامهم
// import '../../driver/screen/driver_home_screen.dart';
// import '../../parent/screen/parent_home_screen.dart';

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
        // سائق — لما تنشئي DriverHomeScreen فعّلي هذا
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
        // );
       
        /*if (roleId == 4 && status == 'pending') {
      // 👈 سائق ومزال الإدارة ما وافقتش عليه
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DriverPendingScreen()),
      );
    } else {
      // ولي أمر أو سائق مقبول
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()), // أو الهوم الحقيقية مستقبلاً
      );
    }
  } else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    );
  }
} */


        // مؤقتاً روح لاختيار الدور
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        // ولي أمر — لما تنشئي ParentHomeScreen فعّلي هذا
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (_) => const ParentHomeScreen()),
        // );
        // مؤقتاً روح لاختيار الدور
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } else {
      // ما سجل دخول — اختيار الدور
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