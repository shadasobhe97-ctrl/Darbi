import 'package:flutter_bloc/flutter_bloc.dart';
import 'driver_registration_state.dart';


class DriverRegistrationCubit extends Cubit<DriverRegistrationState> {
  DriverRegistrationCubit() : super(DriverRegistrationInitial());

  // بيانات المستخدم الأساسية المؤقتة القادمة من شاشة الـ OTP
  Map<String, dynamic> tempUserData = {};

  // جميع البيانات المطلوبة للسائق
  Map<String, dynamic> registrationData = {};

  // حفظ البيانات المبدئية من OTP
  void setTempUserData(Map<String, dynamic> data) {
    tempUserData = data;
    // إضافة البيانات الأساسية لـ registrationData إذا أردنا إرسالها كلها
    registrationData.addAll(data);
  }

  // الخطوة الأولى: بيانات الهوية
  void submitIdentity({
    required String nationalId,
    required String licenseNumber,
    required String licenseExpiry,
    required String gender,
    required String passportPath,
    required String licenseImagePath,
  }) {
    registrationData['national_id'] = nationalId;
    registrationData['license_number'] = licenseNumber;
    registrationData['license_expiry'] = licenseExpiry;
    registrationData['gender'] = gender;
    registrationData['doc_passport_path'] = passportPath;
    registrationData['license_image_path'] = licenseImagePath;

    emit(DriverIdentitySubmitted());
  }

  // الخطوة الثانية: بيانات المركبة
  void submitVehicle({
    required String vehicleModel,
    required String plateNumber,
    required int passengerCount,
    required String manufactureYear,
    required String color,
    required bool hasAC,
    required String vehicleImagePath,
    required String vehicleRegistrationPath,
    required String insurancePath,
  }) {
    registrationData['vehicle_model'] = vehicleModel;
    registrationData['plate_number'] = plateNumber;
    registrationData['passenger_count'] = passengerCount;
    registrationData['manufacture_year'] = manufactureYear;
    registrationData['color'] = color;
    registrationData['has_ac'] = hasAC;
    registrationData['vehicle_image_path'] = vehicleImagePath;
    registrationData['vehicle_registration_path'] = vehicleRegistrationPath;
    registrationData['insurance_image_path'] = insurancePath;

    emit(DriverVehicleSubmitted());
  }

  // الخطوة الثالثة: بيانات الموقع والرفع النهائي للسيرفر
  void submitFullRegistration({
    double? latitude,  // اختيارية — لو تخطى السائق نحفظ 0.0
    double? longitude, // اختيارية — لو تخطى السائق نحفظ 0.0
  }) async {
    registrationData['latitude'] = latitude ?? 0.0;
    registrationData['longitude'] = longitude ?? 0.0;

    emit(DriverRegistrationLoading());

    try {
      /* // هنا يتم فك الكومنت للربط النهائي مع API
      await ApiService.registerDriver(
        driverData: registrationData,
        passportPath: registrationData['doc_passport_path'],
        licenseImagePath: registrationData['license_image_path'],
        vehicleImagePath: registrationData['vehicle_image_path'],
        vehicleRegistrationPath: registrationData['vehicle_registration_path'],
        insurancePath: registrationData['insurance_image_path'],
      );
      */

      // كود تجريبي (Mock) لمحاكاة الإرسال
      await Future.delayed(const Duration(seconds: 2));

      emit(DriverRegistrationSuccess());
    } catch (e) {
      emit(DriverRegistrationError('فشل إرسال البيانات، الرجاء المحاولة مجدداً.'));
    }
  }
}