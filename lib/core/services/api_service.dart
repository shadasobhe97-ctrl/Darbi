import 'package:dio/dio.dart';
import '../../features/auth/data/models/user_model.dart';
import '../utils/storage_service.dart';

class ApiService {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://thirty-hoops-jam.loca.lt/api/', // ← تغيرينه لما تاخذي الرابط من صاحبتك
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  // ===== تسجيل الدخول =====
  // تبعثي: phone, password, platform, device_name
  // تستقبلي: token + بيانات المستخدم
  static Future<UserModel> login({
    required String phone,
    required String password,
    required String platform,
    String? deviceName,
  }) async {
    final response = await dio.post('auth/login', data: {
      'phone_number': phone,
      'password': password,
      'platform': platform,
      if (deviceName != null) 'device_name': deviceName,
    });
    
    // response.data هو JSON جاي من السيرفر
    final Map<String, dynamic> responseData = response.data;
    final Map<String, dynamic> userData = responseData['user'];
    userData['token'] = responseData['access_token'];
    
    return UserModel.fromJson(userData);
  }

  // ===== إنشاء حساب =====
  // تبعثي: fullName, phone, password, altPhone, roleId
  // تستقبلي: token + بيانات المستخدم
static Future<void> register({
    required String fullName,
    required String phone,
    required String password,
    required String altPhone,
    required int roleId,
    required String platform,
    required String deviceName,
  }) async {
    final response = await dio.post('auth/register', data: {
      'full_name': fullName,
      'phone_number': phone,
      'password': password,
      'alternative_phone': altPhone,
      'role_id': roleId,
      'platform': platform,
      if (deviceName != null) 'device_name': deviceName,
    });
    
  }

  // ===== إرسال OTP =====
 // ===== التحقق من OTP =====
  static Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await dio.post('auth/verify-otp', data: {
      'phone_number': phone,
      'otp': otp,
    });

    // السيرفر توا بيرد بالبيانات والتوكن هنا
    final Map<String, dynamic> responseData = response.data;
    final Map<String, dynamic> userData = responseData['user'];
    
    // ضروري تقولي لريان تبعث الـ token تحت اسم 'access_token' في الـ response
    userData['token'] = responseData['access_token']; 
    
    return UserModel.fromJson(userData);
  }

  // ===== إعادة تعيين كلمة المرور =====
  static Future<void> resetPassword({
    required String phone,
    required String newPassword,
  }) async {
    await dio.post('auth/reset-password', data: {
      'phone_number': phone,
      'new_password': newPassword,
    });
  }

  // ===== إضافة الـ Token للـ Header =====
  // تُستدعى بعد تسجيل الدخول
  static void setToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }
}