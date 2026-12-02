import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();
  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends LoginEvent {
  const LoginSubmitted({
    required this.mobileNumber,
    required this.password,
    this.fcmToken,
  });

  final String mobileNumber;
  final String password;
  final String? fcmToken;

  @override
  List<Object?> get props => [mobileNumber, password, fcmToken];
}