abstract class ParentRegistrationState {}

class ParentRegistrationInitial extends ParentRegistrationState {}

class ParentRegistrationLoading extends ParentRegistrationState {}

class ParentRegistrationSuccess extends ParentRegistrationState {}

class ParentRegistrationError extends ParentRegistrationState {
  final String message;
  ParentRegistrationError(this.message);
}