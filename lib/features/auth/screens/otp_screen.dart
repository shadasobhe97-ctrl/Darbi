import 'package:darpi/features/auth/screens/reset_password_screen.dart';
import 'package:darpi/features/auth/state/password_reset_state.dart';
import 'package:darpi/features/driver/driver_registration/cubit/driver_registration_cubit.dart';
import 'package:darpi/features/parent/cubit/parent_cubit.dart';
import 'package:darpi/features/parent/screen/location_screen.dart';
import 'package:darpi/features/auth/cubit/password_reset_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../driver/driver_registration/screens/driver_identity_screen.dart';
import '../cubit/otp_cubit.dart';
import '../state/otp_state.dart';

enum OTPPurpose { register, resetPassword }

class OTPScreen extends StatefulWidget {
  final OTPPurpose purpose;
  final String phoneNumber;

  // بيانات نحتاجها فقط للتسجيل
  final int? roleId;
  final Map<String, dynamic>? tempUserData;

  const OTPScreen({
    super.key,
    required this.purpose,
    required this.phoneNumber,
    required this.roleId,
    required this.tempUserData,
  });

  // كونستراكتر مخصص لإعادة تعيين كلمة المرور
  const OTPScreen.resetPassword({super.key, required this.phoneNumber})
    : purpose = OTPPurpose.resetPassword,
      roleId = null,
      tempUserData = null;

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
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

  // هنا منطق التوجيه الحالي (التجريبي)
  void _onVerifyPressed() {
    String otp = _controllers.map((e) => e.text).join();
    if (otp.length < 4) return;

    if (widget.purpose == OTPPurpose.resetPassword) {
      // تمرير نفس الكيوبت لـ ResetPasswordScreen لمنع الـ ProviderNotFoundException
      final passwordResetCubit = context.read<PasswordResetCubit>();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: passwordResetCubit,
            child: const ResetPasswordScreen(),
          ),
        ),
      );
    } else {
      // [منطق التسجيل الأصلي]:
      if (widget.roleId == 4) {
        // سائق — ننشئ الكيوبت ونمرره
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider<DriverRegistrationCubit>(
              create: (context) => DriverRegistrationCubit(),
              child: const DriverIdentityScreen(),
            ),
          ),
        );
      } else {
        // ولي أمر — ننشئ الكيوبت ونمرره لشاشة الموقع
        final parentCubit = ParentRegistrationCubit();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider<ParentRegistrationCubit>.value(
              value: parentCubit,
              child: const ParentLocationScreen(),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final bgColor = isDarkMode
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final cardColor = isDarkMode ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDarkMode
        ? AppColors.darkBorder
        : AppColors.lightBorder;

    // تعريف محتوى الـ Scaffold ليستخدم في كلتا الحالتين
    Widget buildBody({bool isLoading = false}) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Padding(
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
                  style: AppTextStyles.body(
                    color: Colors.grey,
                  ).copyWith(fontSize: 13.sp, height: 1.5),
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
                              color: AppColors.lightPrimary,
                              width: 2,
                            ),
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
                  isLoading: isLoading,
                  onTap: () {
                    // [النسخة التجريبية]:
                    _onVerifyPressed();

                    /* // [عند الربط النهائي للباك فكي الكومنت هنا]:
                    if (widget.purpose == OTPPurpose.register) {
                      if (_controllers.every((c) => c.text.isNotEmpty)) {
                        context.read<OtpCubit>().verifyOtp(
                              otp: _controllers.map((c) => c.text).join(),
                              phone: widget.phoneNumber,
                              roleId: widget.roleId,
                              userData: widget.tempUserData,
                            );
                      }
                    } else if (widget.purpose == OTPPurpose.resetPassword) {
                      // [الربط لـ إعادة التعيين]: استدعاء دالة التحقق من الـ OTP إن وجدت بالكيوبت
                      // context.read<PasswordResetCubit>().verifyOtp(...);
                    }
                    */
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (widget.purpose == OTPPurpose.resetPassword) {
      return BlocConsumer<PasswordResetCubit, PasswordResetState>(
        listener: (context, state) {
          // هنا يتم الاستماع لحالات الـ PasswordResetCubit
        },
        builder: (context, state) {
          return buildBody(isLoading: state is PasswordResetLoading);
        },
      );
    } else {
      return BlocProvider(
        create: (context) => OtpCubit(),
        child: BlocConsumer<OtpCubit, OtpState>(
          listener: (context, state) {
            // [التسجيل الأصلي للربط بالباك]:
            if (state is OtpSuccess) {
              if (widget.roleId == 4) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider<DriverRegistrationCubit>(
                      create: (_) => DriverRegistrationCubit(),
                      child: const DriverIdentityScreen(),
                    ),
                  ),
                  (route) => false,
                );
              } else {
                final parentCubit = ParentRegistrationCubit();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider<ParentRegistrationCubit>.value(
                      value: parentCubit,
                      child: const ParentLocationScreen(),
                    ),
                  ),
                  (route) => false,
                );
              }
            }
            if (state is OtpError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.errorMsg)));
            }
          },
          builder: (context, state) =>
              buildBody(isLoading: state is OtpLoading),
        ),
      );
    }
  }
}
