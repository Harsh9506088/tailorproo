import 'package:equatable/equatable.dart';
import '../Data/Models/GarmentModel.dart';

enum GarmentActionType { none, edit, delete }
enum GarmentActionStatus { initial, loading, success, failure }

class GarmentActionState extends Equatable {
  final GarmentActionStatus status;
  final GarmentActionType type;
  final int? targetId; // which garment's row is currently loading
  final GarmentModel? updatedGarment;
  final String? errorMessage;

  const GarmentActionState({
    this.status = GarmentActionStatus.initial,
    this.type = GarmentActionType.none,
    this.targetId,
    this.updatedGarment,
    this.errorMessage,
  });

  GarmentActionState copyWith({
    GarmentActionStatus? status,
    GarmentActionType? type,
    int? targetId,
    GarmentModel? updatedGarment,
    String? errorMessage,
  }) {
    return GarmentActionState(
      status: status ?? this.status,
      type: type ?? this.type,
      targetId: targetId ?? this.targetId,
      updatedGarment: updatedGarment,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, type, targetId, updatedGarment, errorMessage];
}