import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class RegisterEvent extends Equatable {
  const RegisterEvent();
  @override
  List<Object?> get props => [];
}

class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted({
    required this.shopName,
    required this.ownerName,
    required this.mobileNumber,
    required this.password,
    required this.confirmPassword,
    required this.address,
    this.shopLogo,
    this.fcmToken,
  });

  final String shopName;
  final String ownerName;
  final String mobileNumber;
  final String password;
  final String confirmPassword;
  final String address;
  final File? shopLogo;
  final String? fcmToken;

  @override
  List<Object?> get props => [
    shopName,
    ownerName,
    mobileNumber,
    password,
    confirmPassword,
    address,
    shopLogo,
    fcmToken,
  ];
}