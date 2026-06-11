import 'package:flutter_bloc/flutter_bloc.dart';
import '../state/otp_state.dart';
// import '../../../core/utils/storage_service.dart'; // للربط النهائي
// import '../../../core/services/api_service.dart';  // للربط النهائي


class OtpCubit extends Cubit<OtpState> {
  OtpCubit() : super(OtpInitial());

  Future<void> verifyOtp({
    required String otp, 
    required String phone, 
    required int roleId,
    Map<String, dynamic>? userData,
  }) async {
    emit(OtpLoading());

    try {
      // [خطوة الربط النهائي]: 
      // 1. مسح الكود التجريبي (Future.delayed)
      // 2. فك الكومنت عن الكود في الأسفل:

      /* // 1. التحقق من الـ OTP من السيرفر
      final userModel = await ApiService.verifyOtp(phone: phone, otp: otp);

      // 2. إذا كان "ولي أمر" (roleId != 4)، نقوم بالتسجيل وحفظ البيانات
      if (roleId != 4 && userData != null) { 
          await ApiService.register(userData: userData);
          
          // حفظ بيانات المستخدم في التخزين المحلي
          await StorageService.saveUserData(
            token: userModel.token!,
            roleId: userModel.roleId!,
            userName: userModel.fullName!,
            userId: userModel.id!,
            status: userModel.status!,
          );
          
          // تفعيل التوكن في الـ ApiService
          ApiService.setToken(userModel.token!);
      }
      */

      // [مؤقت للتشغيل التجريبي - امسحي هذا السطر عند الربط]:
      await Future.delayed(const Duration(seconds: 2));
      
      emit(OtpSuccess("تم التحقق بنجاح!"));

    } catch (e) {
      emit(OtpError("كود التحقق غير صحيح أو حدث خطأ في الاتصال"));
    }
  }
}