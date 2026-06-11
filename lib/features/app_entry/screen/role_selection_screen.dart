import 'package:darpi/features/auth/screens/register_screen.dart';
import 'package:darpi/features/auth/cubit/register_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // استخدام لون الخلفية من AppColors
      backgroundColor: isDarkMode
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text("اختيار الدور"),
        // لا تضعي leading إذا كنتِ تريدين سهم الرجوع التلقائي
        // أو إذا كان لازم تضعيه، اجعليه هكذا ليظهر السهم:
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.pop(context), // هذه هي الدالة المسؤولة عن الرجوع
        ),
      ),
      body: Column(
        children: [
          // 1. الجزء العلوي المقوس مع اللوجو الضخم والبرواز الأزرق
          Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 230.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  // استخدام الـ Primary من AppColors
                  color: isDarkMode
                      ? AppColors.darkPrimary
                      : AppColors.lightPrimary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(50.r),
                    bottomRight: Radius.circular(50.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),

              // اللوجو (البرواز أصبح أزرق برايمري)
              Positioned(
                bottom: -80.h,
                child: Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? AppColors.darkSurface
                        : AppColors.lightSurface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      // استخدام اللون الأساسي للبرواز كما طلبتِ
                      color: isDarkMode
                          ? AppColors.darkPrimary
                          : AppColors.lightPrimary,
                      width: 5.w,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      isDarkMode
                          ? 'assets/images/dark_logo.png'
                          : 'assets/images/ligth_logo.png',
                      width: 165.w,
                      height: 165.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // مسافة مدروسة لرفع المحتوى للأعلى قليلاً
          SizedBox(height: 100.h),

          // نصوص الترحيب باستخدام AppTextStyles
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                Text(
                  "مرحباً بك في دربي",
                  style: AppTextStyles.heading(
                    color: isDarkMode
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ).copyWith(fontSize: 24.sp), // تصغير بسيط للتناسب مع الشاشة
                ),
                SizedBox(height: 10.h),
                Text(
                  "الرجاء اختيار نوع الحساب للمتابعة",
                  style: AppTextStyles.body(
                    color: isDarkMode
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),

          // تقليل المسافة بين الكلام والأزرار لرفعها للأعلى
          SizedBox(height: 35.h),

          // 2. خيارات التسجيل (الأزرار الموحدة)
          // 2. خيارات التسجيل (الأزرار الموحدة المصلحة)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 35.w),
            child: Column(
              children: [
                // زر ولي أمر (يمرر roleId = 1)
                _buildRoleButton(
                  context,
                  isDarkMode: isDarkMode,
                  icon: Icons.family_restroom_rounded,
                  title: "أنا ولي أمر",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider(
                          create: (context) => RegisterCubit(),
                          child: const RegisterScreen(
                            roleId: 3,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 16.h),

                // زر سائق (يمرر roleId = 4)
                _buildRoleButton(
                  context,
                  isDarkMode: isDarkMode,
                  icon: Icons.directions_bus_rounded,
                  title: "أنا سائق",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider(
                          create: (context) => RegisterCubit(),
                          child: const RegisterScreen(
                            roleId: 4,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleButton(
    BuildContext context, {
    required bool isDarkMode,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDarkMode
              ? AppColors.darkPrimary
              : AppColors.lightPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.r),
          ),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. الأيقونة أولاً: لأننا في وضع RTL، ستظهر في أقصى اليمين
            Icon(icon, size: 22.sp, color: Colors.white),

            SizedBox(width: 12.w),

            // 2. النص ثانياً: سيظهر على يسار الأيقونة
            Text(title, style: AppTextStyles.button(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
