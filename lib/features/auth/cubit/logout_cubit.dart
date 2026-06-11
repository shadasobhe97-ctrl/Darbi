import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/storage_service.dart';
// import '../../../../core/services/api_service.dart'; // للربط النهائي


part '../state/logout_state.dart';

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit() : super(LogoutInitial());

  Future<void> logout() async {
    emit(LogoutLoading());

    // 1. نمسح البيانات محلياً أولاً (لضمان خروج المستخدم فوراً)
    await StorageService.clearAll();

    try {
      // 2. نحاول إبلاغ السيرفر (اختياري/للأمان)
      // --- [للربط النهائي]: فكي الكومنت التالي ---
      // await ApiService.logout();

      emit(LogoutSuccess());
    } catch (e) {
      // حتى لو فشل السيرفر، نحن مسحنا البيانات محلياً، إذاً المستخدم خرج بنجاح
      emit(LogoutSuccess());
    }
  }
}
