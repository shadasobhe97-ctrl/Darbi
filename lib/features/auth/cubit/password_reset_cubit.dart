import 'package:darpi/features/auth/state/password_reset_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PasswordResetCubit extends Cubit<PasswordResetState> {
  String? phoneNumber; // نحفظ الهاتف هنا ليبقى معنا

  PasswordResetCubit() : super(PasswordResetInitial());

  // إرسال الـ OTP
  void sendOTP({required String phone}) async {
    this.phoneNumber = phone; 
    emit(PasswordResetLoading());
    try {
      // [للربط النهائي: امسحي الـ delay واستخدمي الكود التالي]
      // await ApiService.sendOtp(phone: phone);
      
      // [للتجربة حالياً]:
      await Future.delayed(const Duration(milliseconds: 1500));
      emit(PasswordResetOTPSent());
    } catch (e) {
      emit(PasswordResetError("خطأ في إرسال الرمز، تأكد من الرقم"));
    }
  }

  // تغيير كلمة المرور
  void resetPassword({required String newPassword}) async {
    if (phoneNumber == null) return;
    emit(PasswordResetLoading());
    try {
      // [للربط النهائي: امسحي الـ delay واستخدمي الكود التالي]
      // await ApiService.resetPassword(phone: phoneNumber!, newPassword: newPassword);
      
      // [للتجربة حالياً]:
      await Future.delayed(const Duration(milliseconds: 1500));
      emit(PasswordResetSuccess());
    } catch (e) {
      emit(PasswordResetError("فشل تغيير كلمة المرور"));
    }
  }
}