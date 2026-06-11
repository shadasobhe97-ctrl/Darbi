sealed class OtpState {}

// الحالة الأولية (قبل ما يدير اليوزر أي شيء)
class OtpInitial extends OtpState {}

// حالة التحميل (لما نضغط تحقق ونستنوا في رد السيرفر)
class OtpLoading extends OtpState {}

// حالة النجاح (الـ OTP صح والتوكن وصل)
class OtpSuccess extends OtpState {
  final String message;
  OtpSuccess(this.message);
}

// حالة الخطأ (الـ OTP غلط أو فيه مشكلة في الاتصال)
class OtpError extends OtpState {
  final String errorMsg;
  OtpError(this.errorMsg);
}