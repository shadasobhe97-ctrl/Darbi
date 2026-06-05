import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../../../core/services/api_service.dart'; // مسار الـ ApiService الخاص بك
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());

  Future<void> submitRegister({
    required String fullName,
    required String phone,
    required String password,
    required String altPhone,
    required int roleId,
  }) async {
    emit(RegisterLoading());

    try {
      // 1. جلب بيانات الجهاز الحقيقية
      final deviceInfo = DeviceInfoPlugin();
      String deviceName = "Unknown";
      if (Platform.isAndroid) {
        deviceName = (await deviceInfo.androidInfo).model;
      } else if (Platform.isIOS) {
        deviceName = (await deviceInfo.iosInfo).utsname.machine;
      }
      String platform = Platform.operatingSystem;

      // 2. الربط مع السيرفر (فك التعليق عند الربط)
      /* await ApiService.register(
        fullName: fullName,
        phone: phone,
        password: password,
        altPhone: altPhone,
        roleId: roleId,
        deviceName: deviceName,
        platform: platform,
      );
      */

      // 3. محاكاة انتظار (امسحي هذا السطر عند الربط)
      await Future.delayed(const Duration(seconds: 2));

      emit(RegisterSuccess());
    } on DioException catch (e) {
      emit(RegisterError(e.response?.data['message'] ?? 'حدث خطأ في الاتصال'));
    } catch (e) {
      emit(RegisterError('خطأ غير متوقع'));
    }
  }
}