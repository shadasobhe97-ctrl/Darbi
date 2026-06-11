import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:darpi/features/auth/state/register_state.dart';
// import 'package:darpi/core/services/api_service.dart'; // للربط النهائي


class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());

  Map<String, dynamic> tempUserData = {};

  Future<void> requestOtp({
    required String fullName,
    required String phone,
    required String password,
    required String altPhone,
    required int roleId,
  }) async {
    emit(RegisterLoading());

    try {
      // 1. جلب بيانات الجهاز
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      String platform = Platform.isAndroid ? 'Android' : 'iOS';
      String deviceName = 'Unknown Device';

      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        deviceName = androidInfo.model; 
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        deviceName = iosInfo.name;
      }

      // 2. تخزين البيانات في "الجيب"
      tempUserData = {
        'full_name': fullName,
        'phone_number': phone,
        'password': password,
        'alternative_phone': altPhone,
        'role_id': roleId,
        'platform': platform,
        'device_name': deviceName,
      };

      // [خطوة الربط النهائي]:
      // 1. امسحي سطر الـ Future.delayed (التجريبي)
      // 2. فكي الكومنت عن سطر الـ ApiService أدناه:

      /* await ApiService.sendOtp(phone: phone); 
      */

      // [مؤقت للتشغيل التجريبي - امسحي هذا السطر عند الربط]:
      await Future.delayed(const Duration(seconds: 2));

      // 3. نجاح العملية ونقل المستخدم لشاشة الـ OTP
      emit(RegisterOtpSent());

    } catch (e) {
      emit(RegisterError('خطأ في إرسال الكود'));
    }
  }
}