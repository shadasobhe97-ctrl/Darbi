import 'package:darpi/features/auth/forgot_password/reset_password_screen.dart';
import 'package:darpi/features/parent/screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // [إضافة للربط]
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../driver/driver_registration/screens/driver_identity_screen.dart';
import 'cubit/otp_cubit.dart'; // [إضافة للربط]
import 'cubit/otp_state.dart'; // [إضافة للربط]

enum OTPPurpose { register, resetPassword }

class OTPScreen extends StatefulWidget {
  final OTPPurpose purpose;
  final String phoneNumber;
  final int roleId; // ← أضفنا roleId باش نعرف نوجه لمين

  const OTPScreen({
    super.key,
    required this.purpose,
    required this.phoneNumber,
    this.roleId = 3, // افتراضي ولي أمر
  });

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes.isNotEmpty) _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var n in _focusNodes) n.dispose();
    super.dispose();
  }

  // هنا منطق التوجيه بعد التحقق (يعمل حالياً بشكل طبيعي)
  void _onVerifyPressed() {
    String otp = _controllers.map((e) => e.text).join();
    if (otp.length < 4) return;

    if (widget.purpose == OTPPurpose.resetPassword) {
      // نسيان كلمة المرور ← شاشة إعادة التعيين
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
      );
    } else {
      // إنشاء حساب جديد ← نتحقق من roleId
      if (widget.roleId == 4) {
        // السائق ← يكمل بقية بياناته
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DriverIdentityScreen()),
          (route) => false,
        );
      } else {
        // ولي الأمر ← واجهته الرئيسية
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const ParentHomeScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final bgColor =
        isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDarkMode ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor =
        isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;

    // [تعديل للربط: لف الشاشة بـ BlocProvider ليكون الـ Cubit متاحاً]
    return BlocProvider(
      create: (context) => OtpCubit(), // نمرر الخدمات هنا
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new,
                color: isDarkMode ? Colors.white : Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        // [تعديل للربط: إضافة BlocConsumer لمراقبة الحالة]
        body: BlocConsumer<OtpCubit, OtpState>(
          listener: (context, state) {
            /* // [عند الربط: فكي الكومنتات هنا]
            if (state is OtpSuccess) {
              // هنا نضع منطق التوجيه الخاص بـ _onVerifyPressed بعد نجاح الـ API
            }
            if (state is OtpError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMsg)));
            }
            */
          },
          builder: (context, state) {
            return Padding(
              padding: EdgeInsets.all(25.w),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40.h),
                    Text(
                      'رمز التحقق',
                      style: AppTextStyles.heading(color: textColor),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.purpose == OTPPurpose.resetPassword
                          ? 'أدخل الرمز المرسل إلى:\n${widget.phoneNumber}\nلإعادة تعيين كلمة المرور'
                          : 'أدخل الرمز المرسل إلى:\n${widget.phoneNumber}\nلتأكيد حسابك الجديد',
                      style: AppTextStyles.body(color: Colors.grey)
                          .copyWith(fontSize: 13.sp, height: 1.5),
                    ),
                    SizedBox(height: 40.h),

                    // مربعات الـ OTP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4, (index) {
                        return SizedBox(
                          width: 60.w,
                          child: TextFormField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: cardColor,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15.r),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15.r),
                                borderSide: const BorderSide(
                                    color: AppColors.lightPrimary, width: 2),
                              ),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty && index < 3) {
                                _focusNodes[index + 1].requestFocus();
                              }
                              if (value.isEmpty && index > 0) {
                                _focusNodes[index - 1].requestFocus();
                              }
                            },
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 50.h),

                    CustomButton(
                      title: 'تحقق',
                      // isLoading: state is OtpLoading, // [عند الربط: فكي الكومنت]
                      onTap: () {
                        // [الحالي: شغال]
                        _onVerifyPressed();

                        /* // [عند الربط: امسحي السطر الفوق وفعلي هذا الكود]
                        if (_controllers.every((c) => c.text.isNotEmpty)) {
                          context.read<OtpCubit>().verifyOtp(
                            otp: _controllers.map((c) => c.text).join(),
                            phone: widget.phoneNumber,
                            roleId: widget.roleId,
                          );
                        }
                        */
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}