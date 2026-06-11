import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // [ضروري للربط]
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import 'otp_screen.dart';
import '../cubit/password_reset_cubit.dart'; // [ضروري للربط]
import '../state/password_reset_state.dart'; // [ضروري للربط]

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // [تعديل]: غلفنا الشاشة بـ BlocProvider ليكون الكيوبت متاحاً لهذه الشاشة ولما بعدها
    return BlocProvider(
      create: (context) => PasswordResetCubit(),
      child: BlocListener<PasswordResetCubit, PasswordResetState>(
        listener: (context, state) {
          // [الربط]: الانتقال للشاشة التالية عند نجاح إرسال الـ OTP
          if (state is PasswordResetOTPSent) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<PasswordResetCubit>(), // تمرير نفس الكيوبت لـ OTPScreen
                  child: OTPScreen.resetPassword(
                    phoneNumber: _phoneController.text.trim(),
                  ),
                ),
              ),
            );
          }
          // [الربط]: إظهار رسالة خطأ في حال فشل الاتصال بالسيرفر
          if (state is PasswordResetError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Scaffold(
          backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: isDarkMode ? Colors.white : Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: BlocBuilder<PasswordResetCubit, PasswordResetState>(
            builder: (context, state) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.all(25.w),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 40.h),
                        Text(
                          "نسيت كلمة المرور؟",
                          style: AppTextStyles.heading(
                              color: isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "أدخل رقم هاتفك لإرسال رمز التحقق (OTP)",
                          style: AppTextStyles.body(color: Colors.grey).copyWith(fontSize: 13.sp),
                        ),
                        SizedBox(height: 40.h),

                        CustomTextField(
                          label: "رقم الهاتف",
                          hint: "09XXXXXXXX",
                          prefixIcon: Icons.phone_android_outlined,
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) return "رقم الهاتف مطلوب";
                            if (!RegExp(r'^09[12345]\d{7}$').hasMatch(value)) return 'رقم الهاتف غير صحيح';
                            return null;
                          },
                        ),
                        SizedBox(height: 40.h),

                        CustomButton(
                          title: "إرسال الرمز",
                          // [الربط]: تفعيل حالة التحميل في الزر
                          isLoading: state is PasswordResetLoading,
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              // [الربط]: استدعاء دالة إرسال الرمز من الكيوبت
                              context.read<PasswordResetCubit>().sendOTP(
                                    phone: _phoneController.text.trim(),
                                  );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}