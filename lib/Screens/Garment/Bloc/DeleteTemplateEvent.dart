import 'package:equatable/equatable.dart';

abstract class DeleteTemplateEvent extends Equatable {
  const DeleteTemplateEvent();
  @override
  List<Object?> get props => [];
}

class DeleteTemplateSubmitted extends DeleteTemplateEvent {
  const DeleteTemplateSubmitted({
    required this.templateId,
    required this.garmentTypeId,
  });

  final int templateId;
  final int garmentTypeId;

  @override
  List<Object?> get props => [templateId, garmentTypeId];
}

class DeleteTemplateReset extends DeleteTemplateEvent {
  const DeleteTemplateReset();
}