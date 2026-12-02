import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class EditProfileEvent extends Equatable {
  const EditProfileEvent();

  @override
  List<Object?> get props => [];
}

class EditProfileSubmitted extends EditProfileEvent {
  const EditProfileSubmitted({
    required this.name,
    required this.mobileNumber,
    this.password,
    this.confirmPassword,
    this.shopName,
    this.shopAddress,
    this.shopLogo,
  });

  final String name;
  final String mobileNumber;
  final String? password;
  final String? confirmPassword;
  final String? shopName;
  final String? shopAddress;
  final File? shopLogo;

  @override
  List<Object?> get props =>
      [name, mobileNumber, password, confirmPassword, shopName, shopAddress, shopLogo];
}