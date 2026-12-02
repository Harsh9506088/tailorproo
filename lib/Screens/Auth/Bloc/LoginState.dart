import 'package:equatable/equatable.dart';
import '../data/models/login_model.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.response,
    this.errorMessage,
  });

  final LoginStatus status;
  final LoginResponse? response;
  final String? errorMessage;

  LoginState copyWith({
    LoginStatus? status,
    LoginResponse? response,
    String? errorMessage,
  }) {
    return LoginState(
      status: status ?? this.status,
      response: response ?? this.response,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, response, errorMessage];
}