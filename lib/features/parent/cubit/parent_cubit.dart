import 'package:darpi/features/parent/states/parent_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ParentRegistrationCubit extends Cubit<ParentRegistrationState> {
  ParentRegistrationCubit() : super(ParentRegistrationInitial());

  // مصفوفة لتجميع بيانات ولي الأمر المؤقتة أثناء التسجيل
  Map<String, dynamic> parentData = {};

  // دالة حفظ وإرسال الموقع النهائي لولي الأمر (تدعم التخطي)
  void submitParentLocation({
    double? latitude,
    double? longitude,
  }) async {
    // إذا قام بعمل تخطي، سيتم إسناد 0.0 أو يمكنك تعديلها حسب رغبة السيرفر
    parentData['latitude'] = latitude ?? 0.0;
    parentData['longitude'] = longitude ?? 0.0;

    emit(ParentRegistrationLoading());

    try {
      // كود تجريبي (Mock) لمحاكاة الإرسال لمدة ثانيتين
      await Future.delayed(const Duration(seconds: 2));

      /* // هنا يتم لاحقاً فك الكومنت للربط النهائي مع الـ API الخاص بولي الأمر
      await ApiService.registerParent(parentData: parentData);
      */

      emit(ParentRegistrationSuccess());
    } catch (e) {
      emit(ParentRegistrationError('فشل حفظ الموقع، الرجاء المحاولة مجدداً.'));
    }
  }
}