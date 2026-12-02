import 'package:equatable/equatable.dart';

abstract class GarmentActionEvent extends Equatable {
  const GarmentActionEvent();
  @override
  List<Object?> get props => [];
}

class GarmentEditSubmitted extends GarmentActionEvent {
  const GarmentEditSubmitted({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
  });

  final int id;
  final String name;
  final String description;
  final String category;

  @override
  List<Object?> get props => [id, name, description, category];
}

class GarmentDeleteSubmitted extends GarmentActionEvent {
  final int id;
  const GarmentDeleteSubmitted(this.id);

  @override
  List<Object?> get props => [id];
}

class GarmentActionReset extends GarmentActionEvent {
  const GarmentActionReset();
}