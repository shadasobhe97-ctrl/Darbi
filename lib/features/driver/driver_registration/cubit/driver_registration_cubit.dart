import 'package:flutter_bloc/flutter_bloc.dart';
import 'driver_registration_state.dart';

class DriverRegistrationCubit extends Cubit<DriverRegistrationState> {
  DriverRegistrationCubit() : super(DriverRegistrationInitial());

  // بيانات الهوية — تُحفظ مؤقتاً
  Map<String, dynamic> identityData = {};
  // بيانات المركبة — تُحفظ مؤقتاً
  Map<String, dynamic> vehicleData = {};

  // الخطوة الأولى: حفظ بيانات الهوية والانتقال للمركبة
  void submitIdentity({
    required String nationalId,
    required String licenseNumber,
    required String licenseExpiry,
    required String gender,
  }) {
    identityData = {
      'national_id': nationalId,
      'license_number': licenseNumber,
      'license_expiry': licenseExpiry,
      'gender': gender,
    };
    emit(DriverIdentitySubmitted());
  }

  // الخطوة الثانية: حفظ بيانات المركبة وإرسال الكل للسيرفر
  void submitVehicleAndSend({
    required String vehicleModel,
    required String plateNumber,
    required int passengerCount,
    required String manufactureYear,
  }) async {
    vehicleData = {
      'vehicle_model': vehicleModel,
      'plate_number': plateNumber,
      'passenger_count': passengerCount,
      'manufacture_year': manufactureYear,
    };

    emit(DriverRegistrationLoading());

    try {
      // محاكاة الإرسال — ستستبدلينه بـ API حقيقي لاحقاً
      await Future.delayed(const Duration(seconds: 2));
      emit(DriverAllDataSent());
    } catch (e) {
      emit(DriverRegistrationError('فشل إرسال البيانات، حاول مجدداً'));
    }
  }
}