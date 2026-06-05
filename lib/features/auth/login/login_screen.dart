import 'package:darpi/core/utils/storage_service.dart';
import 'package:darpi/features/app_entry/screen/role_selection_screen.dart';
import 'package:darpi/features/auth/login/cubit/login_state.dart';
import 'package:darpi/features/driver/screen/home_screen.dart';
import 'package:darpi/features/parent/screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/custom_button.dart';      
import '../../../core/widgets/custom_textfield.dart';   
import 'cubit/login_cubit.dart';                     
import 'package:darpi/features/auth/forgot_password/forgot_password_screen.dart';
import 'package:darpi/features/auth/register/register_screen.dart';

import '../../driver/driver_registration/screens/driver_pending_screen.dart'; // شاشة الانتظار الافتراضية للسائق

class LoginScreen extends StatefulWidget {
  final int? roleId; 
  const LoginScreen({super.key, this.roleId});
  const LoginScreen.fromReset({super.key}) : roleId = null;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currentRoleId = widget.roleId ?? 3; 

    return BlocProvider(
      create: (context) => LoginCubit(),
      child: Scaffold(
        resizeToAvoidBottomInset: true, 
        backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
        body: BlocConsumer<LoginCubit, LoginState>(
          // ===== ✨ الـ listener المعدل والمقفل هندسياً بدون أخطاء =====
          listener: (context, state) {
            if (state is LoginError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMsg), backgroundColor: Colors.redAccent),
              );
            }
            if (state is LoginSuccess) {
              if (state.roleId == 3) {
                // 1️⃣ حالة ولي الأمر: اعرض الرسالة وانقله للهوم سكرين فوراً
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('مرحباً بك يا ولي الأمر!'), backgroundColor: Colors.green),
                );
                
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const ParentHomeScreen()),
                  (route) => false,
                );
              } else if (state.roleId == 4) {
                // 2️⃣ حالة السائق: التشييك التلقائي على الحالة المخزنة قبل الدخول
                StorageService.getUserStatus().then((status) {
                  if (!context.mounted) return;
                  
                  // تحويل النص لحروف صغيرة لتفادي أي لغبطة من السيرفر (Pending أو pending)
                  final currentStatus = status?.toLowerCase();

                  if (currentStatus == 'pending') {
                    // السائق مزال قيد المراجعة والقبول
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('حسابك قيد المراجعة حالياً من قبل الإدارة'), backgroundColor: Colors.orange),
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const DriverPendingScreen()),
                      (route) => false,
                    );
                  } else {
                    // السائق مقبول وجاهز للشغل (الحالة المفعلة)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('مرحباً بك يا كابتن!'), backgroundColor: Colors.green),
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const DriverHomeScreen()),
                      (route) => false,
                    );
                  }
                });
              }
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(isDarkMode), 
                  Padding(
                    padding: EdgeInsets.all(25.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 50.h),
                          Text(
                            "تسجيل الدخول",
                            style: AppTextStyles.heading(
                              color: isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                          ),
                          Text(
                            "مرحباً بعودتك! سجل دخولك للمتابعة",
                            style: AppTextStyles.body(color: Colors.grey).copyWith(fontSize: 13.sp),
                          ),
                          SizedBox(height: 30.h),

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
                          SizedBox(height: 20.h),

                          CustomTextField(
                            label: "كلمة المرور",
                            hint: "********",
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            isObscure: _isObscure,
                            controller: _passwordController,
                            onSuffixIconTap: () => setState(() => _isObscure = !_isObscure),
                            validator: (value) {
                              if (value == null || value.isEmpty) return "كلمة المرور مطلوبة";
                              if (value.length < 6) return "كلمة المرور يجب أن لا تقل عن 6 خانات";
                              if (!RegExp(r'[a-zA-Z]').hasMatch(value)) return "يجب أن تحتوي كلمة المرور على حرف واحد على الأقل";
                              return null;
                            },
                          ),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                                );
                              },
                              child: Text(
                                "نسيت كلمة المرور؟",
                                style: AppTextStyles.body(color: AppColors.lightPrimary).copyWith(fontSize: 13.sp),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),

                          CustomButton(
                            title: "دخول",
                            isLoading: state is LoginLoading,
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<LoginCubit>().login(
                                      phone: _phoneController.text.trim(),
                                      password: _passwordController.text,
                                      roleId: currentRoleId,
                                    );
                              }
                            },
                          ),
                          SizedBox(height: 25.h),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("ليس لديك حساب؟", style: AppTextStyles.body(color: Colors.grey).copyWith(fontSize: 14.sp)),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const RoleSelectionScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "أنشئ حسابك الآن",
                                  style: AppTextStyles.body(color: AppColors.lightPrimary).copyWith(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDarkMode) {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 180.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50.r),
              bottomRight: Radius.circular(50.r),
            ),
          ),
        ),
        Positioned(
          bottom: -50.h,
          child: Container(
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary,
                width: 4.w,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                isDarkMode ? 'assets/images/dark_logo.png' : 'assets/images/ligth_logo.png',
                width: 100.w,
                height: 100.h,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    );
  }
}