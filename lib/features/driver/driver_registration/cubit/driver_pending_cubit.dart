import 'dart:async'; // 👈 مهم جداً لتشغيل المؤقت الدوري (Timer)
import 'package:flutter_bloc/flutter_bloc.dart';
import 'driver_pending_state.dart';

class DriverPendingCubit extends Cubit<DriverPendingState> {
  DriverPendingCubit() : super(DriverPendingInitial());

  Timer? _statusTimer;

  // دالة لبدء الفحص التلقائي كل 10 ثوانٍ (Polling) فور دخول الشاشة
  void startCheckingStatus({required String driverId}) {
    // نضمن إيقاف أي مؤقت قديم أولاً لتفادي تكرار الفحص
    stopCheckingStatus();

    // فحص فوري أول ما تفتح الشاشة بدون انتظار الـ 10 ثوانٍ الأولى
    checkCurrentStatus(driverId);

    // البدء في تكرار الفحص كل 10 ثوانٍ تلقائياً
    _statusTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await checkCurrentStatus(driverId);
    });
  }

  // الدالة التي تتواصل مع السيرفر (ApiService) لفحص الحالة
  Future<void> checkCurrentStatus(String driverId) async {
    try {
      // هنا سيتم لاحقاً جلب الحالة الحقيقية من الـ API الخاص بـ ريان
      // final status = await ApiService.getDriverStatus(driverId);
      
      // كود تجريبي (Mock) لمحاكاة الوضع الحالي
      String mockStatus = "pending"; // غيرها لـ "approved" لتجربة الانتقال التلقائي

      if (mockStatus == "approved") {
        stopCheckingStatus(); // نوقف المؤقت فوراً لأن المهمة تمت
        emit(DriverPendingApproved()); // إرسال حالة القبول للشاشة لكي تنقله للهوم
      } else {
        emit(DriverPendingStillPending()); // ما زال معلق
      }
    } catch (e) {
      // في حال حدوث خطأ شبكة عابر، لا نوقف المؤقت بل ننتظر الدورة القادمة للمحاولة مجدداً
      emit(DriverPendingError('تعذر تحديث الحالة، جاري المحاولة مجدداً...'));
    }
  }

  // دالة مهمة لإيقاف التايمر ومنع تسريب الذاكرة (Memory Leak)
  void stopCheckingStatus() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }

  @override
  Future<void> close() {
    stopCheckingStatus(); // إغلاق التايمر نهائياً فور تدمير الكيوبت أو الخروج من الشاشة
    return super.close();
  }
}