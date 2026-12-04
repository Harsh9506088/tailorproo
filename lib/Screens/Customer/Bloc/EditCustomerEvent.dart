import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class EditCustomerEvent extends Equatable {
  const EditCustomerEvent();
  @override
  List<Object?> get props => [];
}

class EditCustomerSubmitted extends EditCustomerEvent {
  const EditCustomerSubmitted({
    required this.customerId,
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
    this.removeImage = false,
  });

  final int customerId;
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
  final bool removeImage;

  @override
  List<Object?> get props => [
    customerId,
    name,
    mobileNumber,
    email,
    address,
    city,
    state,
    pincode,
    notes,
    image,
    removeImage,
    whatsappOptIn,
  ];
}