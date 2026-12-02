import 'package:equatable/equatable.dart';
import '../Data/Models/GarmentModel.dart';

enum AddGarmentStatus { initial, loading, success, failure }

class AddGarmentState extends Equatable {
  const AddGarmentState({
    this.status = AddGarmentStatus.initial,
    this.garment,
    this.errorMessage,
  });

  final AddGarmentStatus status;
  final GarmentModel? garment;
  final String? errorMessage;

  AddGarmentState copyWith({
    AddGarmentStatus? status,
    GarmentModel? garment,
    String? errorMessage,
  }) {
    return AddGarmentState(
      status: status ?? this.status,
      garment: garment ?? this.garment,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, garment, errorMessage];
}