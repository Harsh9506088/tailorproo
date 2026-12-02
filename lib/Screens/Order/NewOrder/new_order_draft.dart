import 'package:flutter/foundation.dart';

import '../../Customer/Data/Models/CustomerModel.dart';
import '../../Garment/Data/Models/GarmentModel.dart';
import '../Data/Models/OrderModel.dart';

/// One garment in the order, e.g. Shirt × 2, with its measurements and price.
class DraftItem {
  DraftItem(this.garment);

  final GarmentModel garment;
  int quantity = 1;

  /// Measurement name → value as a plain decimal ("38.5").
  final Map<String, String> measurements = {};

  /// Price of one piece, digits only ("450").
  String price = '';

  /// Every measurement this garment's templates ask for, in their order.
  List<String> get fieldNames {
    final seen = <String>{};
    final names = <String>[];
    final templates = [...garment.measurementTemplates];
    for (final template in templates) {
      final fields = [...template.fields]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      for (final field in fields) {
        if (seen.add(field.name)) names.add(field.name);
      }
    }
    return names;
  }

  double get priceValue => double.tryParse(price) ?? 0;
  double get lineTotal => priceValue * quantity;
}

/// Everything the tailor has entered so far in the New Order wizard.
/// Each step reads and changes this one object; listeners rebuild.
class NewOrderDraft extends ChangeNotifier {
  CustomerModel? customer;
  final List<DraftItem> items = [];
  String? photoPath;
  String notes = '';
  DateTime? deliveryDate;
  bool urgent = false;

  /// Advance received, digits only.
  String advance = '';

  bool get isEmpty =>
      customer == null && items.isEmpty && photoPath == null && notes.isEmpty;

  double get total => items.fold(0, (sum, i) => sum + i.lineTotal);
  double get advanceValue => double.tryParse(advance) ?? 0;
  double get balance => total - advanceValue;
  bool get allPriced => items.isNotEmpty && items.every((i) => i.priceValue > 0);

  int quantityOf(GarmentModel garment) =>
      items.where((i) => i.garment.id == garment.id).firstOrNull?.quantity ?? 0;

  void setCustomer(CustomerModel? value) {
    customer = value;
    notifyListeners();
  }

  /// Tapping a garment adds it, or one more piece if it's already there.
  void addPiece(GarmentModel garment) {
    final existing = items.where((i) => i.garment.id == garment.id).firstOrNull;
    if (existing == null) {
      items.add(DraftItem(garment));
    } else {
      existing.quantity++;
    }
    notifyListeners();
  }

  /// Takes one piece away; at zero the garment leaves the order.
  void removePiece(GarmentModel garment) {
    final existing = items.where((i) => i.garment.id == garment.id).firstOrNull;
    if (existing == null) return;
    existing.quantity--;
    if (existing.quantity <= 0) items.remove(existing);
    notifyListeners();
  }

  void setMeasurement(DraftItem item, String field, String value) {
    if (value.isEmpty) {
      item.measurements.remove(field);
    } else {
      item.measurements[field] = value;
    }
    notifyListeners();
  }

  void fillMeasurements(DraftItem item, Map<String, String> values) {
    item.measurements
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void setPrice(DraftItem item, String value) {
    item.price = value;
    notifyListeners();
  }

  void setAdvance(String value) {
    advance = value;
    notifyListeners();
  }

  void setPhoto(String? path) {
    photoPath = path;
    notifyListeners();
  }

  void setNotes(String value) {
    notes = value;
    notifyListeners();
  }

  void setDelivery(DateTime value) {
    deliveryDate = DateTime(value.year, value.month, value.day);
    notifyListeners();
  }

  void setUrgent(bool value) {
    urgent = value;
    notifyListeners();
  }

  CreateOrderRequest toRequest() {
    final first = items.first.garment.measurementTemplates;
    return CreateOrderRequest(
      customerId: customer!.id,
      templateId: first.isNotEmpty ? first.first.id : 0,
      priority: urgent ? 'URGENT' : 'NORMAL',
      deliveryDate: deliveryDate!,
      promisedDate: deliveryDate,
      totalAmount: total,
      advanceAmount: advanceValue,
      discountAmount: 0,
      notes: notes.trim().isEmpty ? null : notes.trim(),
      referenceImagePath: photoPath,
      items: [
        for (final item in items)
          OrderItemInput(
            garmentTypeId: item.garment.id,
            quantity: item.quantity,
            unitPrice: item.priceValue,
            measurements: [
              for (final field in item.fieldNames)
                if ((item.measurements[field] ?? '').isNotEmpty)
                  OrderMeasurementInput(
                    fieldName: field,
                    fieldValue: item.measurements[field]!,
                    unit: 'inch',
                  ),
            ],
          ),
      ],
    );
  }
}
