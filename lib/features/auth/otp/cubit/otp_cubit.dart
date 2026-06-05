import 'package:flutter_bloc/flutter_bloc.dart';
import 'otp_state.dart';

import '../../../../core/utils/storage_service.dart'; // تأكدي من المسار الصحيح

class OtpCubit extends Cubit<OtpState> {
  OtpCubit() : super(OtpInitial());

  void verifyOtp({required String otp, required String phone}) async {
    emit(OtpLoading());

    try {
      /* // [عند الربط: فكي الكومنتات هنا]
      
      // 1. استدعاء الـ API للتحقق
      final userModel = await ApiService.verifyOtp(
        phone: phone,
        otp: otp,
      );

      // 2. إذا نجحنا، نقوم بتخزين بيانات المستخدم والتوكن
      await StorageService.saveUserData(
        token: userModel.token!,
        roleId: userModel.roleId!,
        userName: userModel.fullName!,
        userId: userModel.id!,
        status: userModel.status!,
      );
      
      // 3. ضبط التوكن في الـ Dio ليتم استخدامه في الطلبات القادمة
      ApiService.setToken(userModel.token!);

      emit(OtpSuccess("تم تفعيل الحساب بنجاح!"));
      */

      // [مؤقت للتشغيل الحالي]
      await Future.delayed(const Duration(seconds: 2));
      emit(OtpSuccess("تم التحقق بنجاح!"));

    } catch (e) {
      emit(OtpError("كود التحقق غير صحيح أو حدث خطأ في الاتصال"));
    }
  }
}