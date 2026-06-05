abstract class PasswordResetState {}

class PasswordResetInitial extends PasswordResetState {}

// حالات إرسال الرمز للـ OTP
class PasswordResetLoading extends PasswordResetState {}
class PasswordResetOTPSent extends PasswordResetState {}
class PasswordResetError extends PasswordResetState {
  final String message;
  PasswordResetError(this.message);
}

// حالة التحقق من الـ OTP بنجاح
class PasswordResetOTPSuccess extends PasswordResetState {}

// حالة تغيير الباسورد النهائي بنجاح
class PasswordResetSuccess extends PasswordResetState {}