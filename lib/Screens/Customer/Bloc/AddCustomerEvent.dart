import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class AddCustomerEvent extends Equatable {
  const AddCustomerEvent();
  @override
  List<Object?> get props => [];
}

class AddCustomerSubmitted extends AddCustomerEvent {
  const AddCustomerSubmitted({
    required this.name,
    required this.mobileNumber,
    this.email,
    required this.address,
    this.city,
    this.state,
    this.pincode,
    this.notes,
    this.image,
    this.whatsappOptIn = true,
  });

  final String name;
  final String mobileNumber;
  final String? email;
  final String address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? notes;
  final File? image;
  final bool whatsappOptIn;

  @override
  List<Object?> get props => [
    name,
    mobileNumber,
    email,
    address,
    city,
    state,
    pincode,
    notes,
    image,
    whatsappOptIn,
  ];
}