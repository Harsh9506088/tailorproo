import 'package:equatable/equatable.dart';

abstract class AddGarmentEvent extends Equatable {
  const AddGarmentEvent();
  @override
  List<Object?> get props => [];
}

class AddGarmentSubmitted extends AddGarmentEvent {
  const AddGarmentSubmitted({
    required this.name,
    required this.description,
    required this.category,
  });

  final String name;
  final String description;
  final String category;

  @override
  List<Object?> get props => [name, description, category];
}