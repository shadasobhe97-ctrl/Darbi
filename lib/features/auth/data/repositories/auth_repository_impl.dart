import 'package:darpi/core/services/api_service.dart';
import 'package:dio/dio.dart';
import '../../../../core/utils/storage_service.dart'; // تأكد من مسار الملف عندك
import '../models/user_model.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  
  @override
  Future<UserModel> login({
    required String phone,
    required String password,
    required String platform,
    String? deviceName,
  }) async {
    try {
      // 1. طلب تسجيل الدخول من الـ API
      final user = await ApiService.login(
        phone: phone,
        password: password,
        platform: platform,
        deviceName: deviceName,
      );
      
      // 2. طالما نجح التوصيل، نحفظ البيانات محلياً في الهاتف فوراً
      await StorageService.saveUserData(
        token: user.token ?? '', // تأكد من أسماء المتغيرات داخل الـ UserModel متعك
        roleId: user.roleId ?? 0,
        userName: user.fullName ?? '',
        userId: user.id ?? 0,
        status: user.status ?? '',
      );
      
      // 3. نثبت التوكن في الـ Headers متع الـ Dio للمكالمات الجاية
      ApiService.setToken(user.token ?? '');
      
      return user;
    } on DioException catch (e) {
      // هنا الكود النظيف: نشدوا خطأ الـ API ونطلعوا الرسالة اللي باعتتها ريان من السيرفر
      final errorMessage = e.response?.data['message'] ?? 'حدث خطأ ما، حاول مجدداً';
      throw errorMessage;
    }
  }

  @override
  Future<void> sendOtp({required String phone}) async {
    try {
      await ApiService.sendOtp(phone: phone);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'فشل إرسال رمز التحقق';
    }
  }

  @override
  Future<UserModel> verifyOtp({required String phone, required String otp}) async {
    try {
      final user = await ApiService.verifyOtp(phone: phone, otp: otp);
      return user;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'رمز التحقق غير صحيح';
    }
  }

  @override
  Future<void> register({required Map<String, dynamic> userData}) async {
    try {
      await ApiService.register(userData: userData);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'فشل إنشاء الحساب';
    }
  }

  @override
  Future<void> resetPassword({required String phone, required String newPassword}) async {
    try {
      await ApiService.resetPassword(phone: phone, newPassword: newPassword);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'فشل إعادة تعيين كلمة المرور';
    }
  }

  @override
  Future<void> logout() async {
    try {
      await ApiService.logout();
      await StorageService.clearAll();
    } catch (e) {
      // حتى لو فشل السيرفر، نمسح البيانات محلياً لضمان خروج المستخدم
      await StorageService.clearAll();
      throw 'حدث خطأ أثناء تسجيل الخروج';
    }
  }
}