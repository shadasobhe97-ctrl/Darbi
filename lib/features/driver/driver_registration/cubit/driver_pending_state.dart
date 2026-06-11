abstract class DriverPendingState {}

class DriverPendingInitial extends DriverPendingState {}

class DriverPendingCheckingStatus extends DriverPendingState {} // جاري فحص الحالة الحالية

class DriverPendingStillPending extends DriverPendingState {} // ما زال الحساب تحت المراجعة

class DriverPendingApproved extends DriverPendingState {} // تم القبول بنجاح! 😍

class DriverPendingError extends DriverPendingState {
  final String message;
  DriverPendingError(this.message);
}