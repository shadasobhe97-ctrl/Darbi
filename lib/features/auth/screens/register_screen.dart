import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // [إضافة للربط]
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/widgets/custom_button.dart';
import 'otp_screen.dart';
import '../cubit/register_cubit.dart'; // [إضافة للربط]
import '../state/register_state.dart';   // [إضافة للربط]

class RegisterScreen extends StatefulWidget {
  final int roleId;
  const RegisterScreen({super.key, required this.roleId});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isObscurePassword = true;
  bool _isObscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final backgroundColor = isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'إنشاء حساب جديد',
          style: AppTextStyles.heading(color: textColor).copyWith(fontSize: 18.sp),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<RegisterCubit, RegisterState>(
        listener: (context, state) {
          if (state is RegisterOtpSent) {
            final tempUserData = context.read<RegisterCubit>().tempUserData;
            Navigator.push(context, MaterialPageRoute(builder: (context) => OTPScreen(
              purpose: OTPPurpose.register,
              phoneNumber: _phoneController.text.trim(),
              roleId: widget.roleId,
              tempUserData: tempUserData,
            )));
          }
          if (state is RegisterError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMsg)));
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 24.h),
                          CustomTextField(
                            label: 'الاسم الكامل',
                            hint: 'أدخل اسمك الثلاثي باللقب',
                            prefixIcon: Icons.person_outline,
                            controller: _nameController,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'الاسم الكامل مطلوب';
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            label: 'رقم الهاتف الأساسي',
                            hint: '09xxxxxxxx',
                            prefixIcon: Icons.phone_android_outlined,
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'رقم الهاتف مطلوب';
                              if (!RegExp(r'^09[12345]\d{7}$').hasMatch(value)) return 'رقم الهاتف الليبي غير صحيح';
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            label: 'رقم هاتف احتياطي (الطوارئ)',
                            hint: '09xxxxxxxx',
                            prefixIcon: Icons.contact_phone_outlined,
                            controller: _altPhoneController,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'رقم الطوارئ مطلوب';
                              if (!RegExp(r'^09[12345]\d{7}$').hasMatch(value)) return 'رقم الهاتف غير صحيح';
                              if (value == _phoneController.text) return 'يجب أن يكون مختلفاً عن الرقم الأساسي';
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            label: 'كلمة المرور',
                            hint: '••••••••',
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            isObscure: _isObscurePassword,
                            controller: _passwordController,
                            onSuffixIconTap: () => setState(() => _isObscurePassword = !_isObscurePassword),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
                              if (value.length < 6) return 'يجب أن لا تقل كلمة المرور عن 6 خانات';
                              bool hasLetter = RegExp(r'[a-zA-Z\u0621-\u064A]').hasMatch(value);
                              if (!hasLetter) return 'يجب أن تحتوي كلمة المرور على حرف واحد على الأقل';
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            label: 'تأكيد كلمة المرور',
                            hint: '••••••••',
                            prefixIcon: Icons.lock_clock_outlined,
                            isPassword: true,
                            isObscure: _isObscureConfirmPassword,
                            controller: _confirmPasswordController,
                            onSuffixIconTap: () => setState(() => _isObscureConfirmPassword = !_isObscureConfirmPassword),
                            validator: (value) => value != _passwordController.text ? 'كلمتا المرور غير متطابقتين' : null,
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                  child: CustomButton(
                    title: 'التالي',
                    isLoading: state is RegisterLoading,
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        // استدعاء دالة الكيوبت مع محاكاة (Mock)
                        context.read<RegisterCubit>().requestOtp(
                          fullName: _nameController.text.trim(),
                          phone: _phoneController.text.trim(),
                          password: _passwordController.text,
                          altPhone: _altPhoneController.text.trim(),
                          roleId: widget.roleId,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}