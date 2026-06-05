import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:darpi/features/auth/data/models/user_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utils/storage_service.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  Future<void> login({
    required String phone,
    required String password,
    required int roleId,
  }) async {
    // 1 — أخبر الشاشة إن في تحميل
    emit(LoginLoading());

    try {
      // 2 — جلب المنصة واسم الجهاز
      String platformName = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'web');
      String deviceName = 'Unknown Device';

      try {
        final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        if (Platform.isAndroid) {
          AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
          deviceName = androidInfo.model;
        } else if (Platform.isIOS) {
          IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
          deviceName = iosInfo.name;
        } else if (Platform.isWindows) {
          WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;
          deviceName = windowsInfo.computerName;
        } else if (Platform.isMacOS) {
          MacOsDeviceInfo macInfo = await deviceInfo.macOsInfo;
          deviceName = macInfo.computerName;
        }
      } catch (e) {
        deviceName = 'Unknown Device';
      }

      // 3 — بعث البيانات للسيرفر وانتظر الرد
      final user = await ApiService.login(
        phone: phone,
        password: password,
        platform: platformName,
        deviceName: deviceName,
      );

      // 3 — احفظ الـ token في ذاكرة الهاتف
      await StorageService.saveUserData(
        token: user.token,
        roleId: user.roleId,
        userName: user.fullName,
        userId: user.id,
        status: user.status ?? 'inactive',  
      );

      // 4 — ضيف الـ token للـ Header باش يتبعث مع كل طلب جاي
      ApiService.setToken(user.token);

      // 5 — أخبر الشاشة بالنجاح
      emit(LoginSuccess(user.roleId));

    } on DioException catch (e) {
      // خطأ من السيرفر — مثلاً كلمة مرور خاطئة
      final msg = e.response?.data['message'] ?? 'فشل الاتصال بالسيرفر';
      emit(LoginError(msg));

    } catch (e) {
      emit(LoginError('حدث خطأ غير متوقع'));
    }
  }
}