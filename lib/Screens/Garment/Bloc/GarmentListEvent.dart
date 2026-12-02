import 'package:equatable/equatable.dart';

import '../Data/Models/GarmentModel.dart';
import '../Data/Models/TemplateModel.dart';

abstract class GarmentListEvent extends Equatable {
  const GarmentListEvent();
  @override
  List<Object?> get props => [];
}

class GarmentListRequested extends GarmentListEvent {
  const GarmentListRequested();
}

class GarmentListLoadMoreRequested extends GarmentListEvent {
  const GarmentListLoadMoreRequested();
}

/// Locally inserts a newly created garment at the top of the list without
/// a full re-fetch, so the "Add Category" flow feels instant.
class GarmentAddedLocally extends GarmentListEvent {
  const GarmentAddedLocally(this.garment);
  final dynamic garment; // GarmentModel — kept dynamic to avoid circular import here

  @override
  List<Object?> get props => [garment];
}

class GarmentUpdatedLocally extends GarmentListEvent {
  final GarmentModel garment;
  const GarmentUpdatedLocally(this.garment);
  @override
  List<Object?> get props => [garment];
}

class GarmentRemovedLocally extends GarmentListEvent {
  final int id;
  const GarmentRemovedLocally(this.id);
  @override
  List<Object?> get props => [id];
}


/// Optimistically patches a single garment's measurementTemplates in the
/// current list right after a field/template is created, so the UI
/// updates instantly without waiting on a full re-fetch.

class GarmentTemplateAddedLocally extends GarmentListEvent {
  const GarmentTemplateAddedLocally({
    required this.garmentTypeId,
    required this.template,
  });

  final int garmentTypeId;
  final TemplateModel template;

  @override
  List<Object?> get props => [garmentTypeId, template];
}

class GarmentTemplateRemovedLocally extends GarmentListEvent {
  const GarmentTemplateRemovedLocally({
    required this.garmentTypeId,
    required this.templateId,
  });

  final int garmentTypeId;
  final int templateId;

  @override
  List<Object?> get props => [garmentTypeId, templateId];
}