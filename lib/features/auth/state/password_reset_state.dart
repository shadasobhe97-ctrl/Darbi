abstract class PasswordResetState {}

class PasswordResetInitial extends PasswordResetState {}

// حالة التحميل (تظهر أثناء انتظار السيرفر)
class PasswordResetLoading extends PasswordResetState {}

// حالة نجاح إرسال كود الـ OTP
class PasswordResetOTPSent extends PasswordResetState {}

// حالة النجاح النهائي لتغيير كلمة المرور
class PasswordResetSuccess extends PasswordResetState {}

// حالة الخطأ (تستخدم لإظهار رسالة للمستخدم)
class PasswordResetError extends PasswordResetState {
  final String message;
  PasswordResetError(this.message);
}