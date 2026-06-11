import 'package:darpi/features/auth/data/models/user_model.dart';
import 'package:dio/dio.dart';
import 'package:darpi/core/utils/storage_service.dart'; // 👈 ضفنا الإستيراد هذا عشان نقرأ التوكن للـ logout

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

  // 1. إرسال رقم الهاتف فقط (هذا اللي بتستدعيه في الكيوبت بتاعك)
  static Future<void> sendOtp({required String phone}) async {
    // السيرفر هنا يستقبل الرقم ويبعت الـ SMS
    await dio.post('auth/send-otp', data: {
 'phone_number': phone,
    });
  }

  // 2. إرسال الحزمة كاملة (هذا اللي بتستدعيه بعد ما ينجح الـ OTP)
  // الدالة هذي بتاخد الـ Map (tempUserData) اللي عندك في الكيوبت وتبعته كله
  static Future<void> register({required Map<String, dynamic> userData}) async {
    await dio.post('auth/register', data: userData);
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

  // ===== تسجيل بيانات السائق (بعد رفع الوثائق والصور) =====
  /* // هنا يتم فك الكومنت للربط النهائي مع سيرفر ريان
  static Future<void> registerDriver({
    required Map<String, dynamic> driverData,
    required String passportPath,
    required String licenseImagePath,
    required String vehicleImagePath,
    required String vehicleRegistrationPath,
    required String insurancePath,
  }) async {
    FormData formData = FormData.fromMap({
      ...driverData, // يحتوي على (الاسم، الهاتف، الرقم الوطني، الرخصة، ونوع المركبة، موديلها، لونها، رقم اللوحة، سنة الصنع، السعة، المكيف)
      'doc_passport_path': await MultipartFile.fromFile(passportPath),
      'license_image': await MultipartFile.fromFile(licenseImagePath),
      'vehicle_image': await MultipartFile.fromFile(vehicleImagePath),
      'vehicle_registration': await MultipartFile.fromFile(vehicleRegistrationPath),
      'insurance_image': await MultipartFile.fromFile(insurancePath),
    });

    await dio.post('driver/register', data: formData);
  }
  */

  // ==========================================
  // 🚪 👈 دالة تسجيل الخروج المضافة (جديدة ومهمة جداً) =====
  // ==========================================
  // [مكان الربط]: تستدعى داخل الـ LogoutCubit لإلغاء صلاحية التوكن من السيرفر
  static Future<void> logout() async {
    // جلب التوكن الحالي المخزن في الـ Storage بنظام الـ Future القديم متيرك
    final String? token = await StorageService.getToken();

    await dio.post(
      'auth/logout',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token', // نبعثوا التوكن في الهيدر باش ريان تعرف أي مستخدم يدير في خروج
        },
      ),
    );
  }
}