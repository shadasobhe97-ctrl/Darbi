sealed class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  final int roleId; 
  LoginSuccess(this.roleId);
}

class LoginError extends LoginState {
  final String errorMsg;
  LoginError(this.errorMsg);
}