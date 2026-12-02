import 'package:equatable/equatable.dart';
import '../Data/Models/TemplateModel.dart';

enum AddTemplateStatus { initial, loading, success, failure }

class AddTemplateState extends Equatable {
  const AddTemplateState({
    this.status = AddTemplateStatus.initial,
    this.template,
    this.targetGarmentId,
    this.errorMessage,
  });

  final AddTemplateStatus status;
  final TemplateModel? template;
  final int? targetGarmentId;
  final String? errorMessage;

  AddTemplateState copyWith({
    AddTemplateStatus? status,
    TemplateModel? template,
    int? targetGarmentId,
    String? errorMessage,
  }) {
    return AddTemplateState(
      status: status ?? this.status,
      template: template ?? this.template,
      targetGarmentId: targetGarmentId ?? this.targetGarmentId,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, template, targetGarmentId, errorMessage];
}