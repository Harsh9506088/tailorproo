import 'package:equatable/equatable.dart';

enum DeleteTemplateStatus { initial, loading, success, failure }

class DeleteTemplateState extends Equatable {
  const DeleteTemplateState({
    this.status = DeleteTemplateStatus.initial,
    this.templateId,
    this.garmentTypeId,
    this.errorMessage,
  });

  final DeleteTemplateStatus status;
  final int? templateId;
  final int? garmentTypeId;
  final String? errorMessage;

  DeleteTemplateState copyWith({
    DeleteTemplateStatus? status,
    int? templateId,
    int? garmentTypeId,
    String? errorMessage,
  }) {
    return DeleteTemplateState(
      status: status ?? this.status,
      templateId: templateId ?? this.templateId,
      garmentTypeId: garmentTypeId ?? this.garmentTypeId,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, templateId, garmentTypeId, errorMessage];
}