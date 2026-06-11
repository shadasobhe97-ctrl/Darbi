import 'package:darpi/core/utils/storage_service.dart';
import 'package:darpi/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';

class DriverPendingScreen extends StatelessWidget {
  const DriverPendingScreen({super.key});

  void _contactSupport(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('جاري فتح الواتساب للتواصل مع الدعم الفني...'), backgroundColor: Colors.blue),
    );
  }

  // 👈 دالة تسجيل الخروج المحدثة بالكامل
  void _logout(BuildContext context) async {
    await StorageService.clearAll(); // مسح التوكين والبيانات
    if (!context.mounted) return;
    
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    final primaryColor = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;
    final backgroundColor = isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final surfaceColor = isDarkMode ? AppColors.darkCard : AppColors.lightSurface;
    final textColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subTextColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderSideColor = isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                
                // أنيميشن أو أيقونة تعبر عن الانتظار والمراجعة باللون الأساسي
                Container(
                  padding: EdgeInsets.all(24.r),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.hourglass_top_rounded,
                    size: 80.sp,
                    color: primaryColor,
                  ),
                ),
                SizedBox(height: 32.h),

                // العنوان الرئيسي
                Text(
                  'طلبك قيد المراجعة والتدقيق',
                  style: AppTextStyles.heading(color: textColor).copyWith(fontSize: 22.sp),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),

                // النص التوضيحي للسائق
                Text(
                  'مرحباً بك في فريق دربي! أرسلنا وثائقك وبيانات مركبتك إلى قسم الجودة والأمان للمراجعة. سيتم تفعيل حسابك خلال 24 ساعة كحد أقصى لتتمكن من استقبال الرحلات.',
                  style: AppTextStyles.body(color: subTextColor).copyWith(fontSize: 14.sp, height: 1.6),
                  textAlign: TextAlign.center,
                ),
                
                const Spacer(),

                // كرت الدعم الفني عند الحاجة
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: borderSideColor),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.support_agent_rounded, color: primaryColor, size: 24.sp),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'هل لديك أي استفسار؟',
                              style: AppTextStyles.body(color: textColor).copyWith(fontWeight: FontWeight.bold, fontSize: 13.sp),
                            ),
                            Text(
                              'يمكنك التواصل مع فريق الدعم مباشرة.',
                              style: TextStyle(color: subTextColor.withOpacity(0.7), fontSize: 11.sp),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _contactSupport(context),
                        child: Text(
                          'تواصل معنا',
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 13.sp),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // زر تسجيل الخروج للرجوع
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderSideColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                    ),
                    onPressed: () => _logout(context),
                    child: Text(
                      'تسجيل الخروج والرجوع',
                      style: AppTextStyles.button(color: textColor).copyWith(fontSize: 15.sp),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}