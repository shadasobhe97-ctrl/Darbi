import 'package:flutter_bloc/flutter_bloc.dart';
import 'password_reset_state.dart';

class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit() : super(PasswordResetInitial());

  // 1. ميثود إرسال الرمز
  void sendOTP({required String phone}) async {
    emit(PasswordResetLoading());
    try {
      // التعديل هني: استخدمنا milliseconds بدل seconds الكسرية
      await Future.delayed(const Duration(milliseconds: 1500));
      emit(PasswordResetOTPSent());
    } catch (e) {
      emit(PasswordResetError("خطأ في إرسال الرمز، تأكد من الرقم"));
    }
  }

  // 3. ميثود حفظ كلمة المرور الجديدة
  void resetPassword({required String newPassword}) async {
    // وتأكدي أن اسمها void مش class
    emit(PasswordResetLoading());
    try {
      // التعديل هني أيضاً: 1500 ملي ثانية
      await Future.delayed(const Duration(milliseconds: 1500));
      emit(PasswordResetSuccess());
    } catch (e) {
      emit(PasswordResetError("فشل تغيير كلمة المرور"));
    }
  }
}
