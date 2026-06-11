import 'package:darpi/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../cubit/password_reset_cubit.dart';
import '../state/password_reset_state.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordResetScreenState();
}

class _ResetPasswordResetScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isObscure1 = true;
  bool _isObscure2 = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // [تعديل]: غلفنا الشاشة بـ BlocListener للاستماع لحالة النجاح أو الخطأ
    return BlocListener<PasswordResetCubit, PasswordResetState>(
      listener: (context, state) {
        if (state is PasswordResetSuccess) {
          // عند النجاح ننتقل لشاشة الدخول ونمسح كل ما سبق
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen.fromReset()),
            (route) => false,
          );
        } else if (state is PasswordResetError) {
          // إظهار رسالة الخطأ القادمة من السيرفر أو الكيوبت
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(25.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40.h),
                    Text("تعيين كلمة مرور جديدة", style: AppTextStyles.heading(color: isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                    SizedBox(height: 8.h),
                    Text("أدخل كلمة المرور الجديدة القوية ولتكن من 6 خانات على الأقل", style: AppTextStyles.body(color: Colors.grey).copyWith(fontSize: 13.sp)),
                    SizedBox(height: 40.h),

                    CustomTextField(
                      label: "كلمة المرور الجديدة",
                      hint: "********",
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      isObscure: _isObscure1,
                      controller: _passwordController,
                      onSuffixIconTap: () => setState(() => _isObscure1 = !_isObscure1),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "الحقل مطلوب";
                        if (value.length < 6) return "يجب أن لا تقل عن 6 خانات";
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    CustomTextField(
                      label: "تأكيد كلمة المرور",
                      hint: "********",
                      prefixIcon: Icons.lock_clock_outlined,
                      isPassword: true,
                      isObscure: _isObscure2,
                      controller: _confirmPasswordController,
                      onSuffixIconTap: () => setState(() => _isObscure2 = !_isObscure2),
                      validator: (value) {
                        if (value != _passwordController.text) return "كلمات المرور غير متطابقة";
                        return null;
                      },
                    ),
                    
                    SizedBox(height: 50.h),

                    // [تعديل]: استخدام BlocBuilder لربط حالة التحميل بالزر
                    BlocBuilder<PasswordResetCubit, PasswordResetState>(
                      builder: (context, state) {
                        return CustomButton(
                          title: "حفظ وتغيير",
                          isLoading: state is PasswordResetLoading, // الزر يظهر حالة التحميل
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              // [الربط]: استدعاء الميثود من الكيوبت
                              context.read<PasswordResetCubit>().resetPassword(
                                    newPassword: _passwordController.text.trim(),
                                  );
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}