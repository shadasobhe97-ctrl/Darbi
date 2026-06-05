import 'package:darpi/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  static TextStyle heading({required Color color}) {
    return GoogleFonts.tajawal(
      fontSize: 28.sp,
      fontWeight: FontWeight.bold,
      color: color,
    );
  }

  static TextStyle body({required Color color}) {
    return GoogleFonts.tajawal(
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }

  static TextStyle button({required Color color}) {
    return GoogleFonts.tajawal(
      fontSize: 18.sp,
      fontWeight: FontWeight.bold,
      color: color,
    );
  }

  static TextStyle inputTextStyle({required Color color}) {
    return GoogleFonts.tajawal(
      fontSize: 16.sp,
      fontWeight: FontWeight.normal,
      color: color,
    );
  }
    static TextStyle hintTextStyle() {
    return GoogleFonts.tajawal(
      fontSize: 14.sp,
      fontWeight: FontWeight.normal,
      color: AppColors.lightTextSecondary.withValues(alpha: 0.7),
    );
  }

}






//هدا في حاله ان منبيش نستخدم المكتبه الجاهزه  ونبي نستخدم شي موجود ف لاتر 
/*import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  
  // 1. قالب العناوين الكبيرة (متجاوب يدوياً)
  static TextStyle heading(BuildContext context, {required Color color}) {
    // يدوياً: نأخذ عرض الشاشة ونقسمه على 15 ليصنع نسبة وتناسب للخط
    double responsiveSize = MediaQuery.of(context).size.width / 15;
    
    return GoogleFonts.tajawal(
      fontSize: responsiveSize, // الحجم أصبح نسبياً متغيراً يدوياً
      fontWeight: FontWeight.bold,
      color: color,
    );
  }

  // 2. قالب النصوص العادية (متجاوب يدوياً)
  static TextStyle body(BuildContext context, {required Color color}) {
    double responsiveSize = MediaQuery.of(context).size.width / 25; // نسبة أصغر للنص العادي
    return GoogleFonts.tajawal(
      fontSize: responsiveSize,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }

  // 3. 💥 إضافة قالب مخصص لنصوص الـ TextField (الكتابة والهنت)
  static TextStyle textFieldStyle(BuildContext context, {required Color color}) {
    double responsiveSize = MediaQuery.of(context).size.width / 26; // نسبة تناسب حقول الإدخال
    return GoogleFonts.tajawal(
      fontSize: responsiveSize,
      fontWeight: FontWeight.normal, // خط عادي ليس سميكاً للكتابة
      color: color,
    );
  }
}*/