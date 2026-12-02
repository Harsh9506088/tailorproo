import 'package:equatable/equatable.dart';
import '../Data/Models/TemplateModel.dart';

abstract class AddTemplateEvent extends Equatable {
  const AddTemplateEvent();
  @override
  List<Object?> get props => [];
}

class AddTemplateSubmitted extends AddTemplateEvent {
  const AddTemplateSubmitted({
    required this.garmentTypeId,
    required this.name,
    required this.description,
    required this.gender,
    required this.fields,
  });

  final int garmentTypeId;
  final String name;
  final String description;
  final String gender;
  final List<TemplateFieldInput> fields;

  @override
  List<Object?> get props => [garmentTypeId, name, description, gender, fields];
}