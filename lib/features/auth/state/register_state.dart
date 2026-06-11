// register_state.dart

// استخدام sealed class هو أفضل ممارسة في Bloc للتحكم في الحالات وضمان شموليتها
sealed class RegisterState {}

// 1. الحالة الابتدائية: الشاشة في وضعها العادي قبل أي تفاعل
class RegisterInitial extends RegisterState {}

// 2. حالة التحميل: تظهر أثناء إرسال البيانات للسيرفر (يتم استخدامها في زر الـ Loading)
class RegisterLoading extends RegisterState {}

// 3. حالة النجاح: تظهر عندما يتم إرسال الـ OTP بنجاح من السيرفر
// [ملاحظة]: عند هذه الحالة، يقوم الـ BlocConsumer في واجهة المستخدم بالانتقال لشاشة الـ OTP
class RegisterOtpSent extends RegisterState {}

// 4. حالة الخطأ: تظهر إذا حدث فشل في الاتصال أو رفض السيرفر للبيانات
class RegisterError extends RegisterState {
  final String errorMsg; // رسالة الخطأ القادمة من السيرفر أو الـ Exception
  
  RegisterError(this.errorMsg);
}

/*
  [ملخص الربط]:
  - عندما يضغط المستخدم على "التالي"، نرسل حالة RegisterLoading.
  - إذا نجح طلب الـ API، نرسل حالة RegisterOtpSent.
  - إذا فشل الطلب، نرسل حالة RegisterError مع نص الخطأ.
*/