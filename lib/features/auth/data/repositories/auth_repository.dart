import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> login({
    required String phone,
    required String password,
    required String platform,
    String? deviceName,
  });
  Future<void> sendOtp({required String phone});
  Future<UserModel> verifyOtp({required String phone, required String otp});
  Future<void> register({required Map<String, dynamic> userData});
  Future<void> resetPassword({required String phone, required String newPassword});
  Future<void> logout();
}