abstract class DriverRegistrationState {}

class DriverRegistrationInitial extends DriverRegistrationState {}

class DriverRegistrationLoading extends DriverRegistrationState {}

class DriverIdentitySubmitted extends DriverRegistrationState {}

class DriverVehicleSubmitted extends DriverRegistrationState {}

class DriverLocationSubmitted extends DriverRegistrationState {}

class DriverAllDataSent extends DriverRegistrationState {}

class DriverRegistrationSuccess extends DriverRegistrationState {}

class DriverRegistrationError extends DriverRegistrationState {
  final String message;
  DriverRegistrationError(this.message);
}