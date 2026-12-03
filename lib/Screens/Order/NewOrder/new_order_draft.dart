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

  /// A line about this garment kept from an order being edited.
  String? description;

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

  /// Discount given; kept from an order being edited, zero for new ones.
  double discount = 0;

  /// The photo an edited order had when it was opened, so taking it off can
  /// be sent as a removal.
  String? originalPhoto;

  /// Builds a draft holding an existing order, so the same steps that take
  /// a new order can change this one. [garments] are the shop's garments;
  /// an item whose garment has since been deleted is left out.
  factory NewOrderDraft.fromOrder(OrderDetailModel order, List<GarmentModel> garments) {
    String plain(String v) {
      final n = double.tryParse(v) ?? 0;
      return n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toString();
    }

    final draft = NewOrderDraft();
    final c = order.customer;
    if (c != null) {
      draft.customer = CustomerModel(
        id: c.id,
        shopId: 0,
        name: c.name,
        mobileNumber: c.mobileNumber,
        email: null,
        address: '',
        city: null,
        state: null,
        pincode: null,
        notes: null,
        image: null,
        createdAt: '',
        updatedAt: '',
      );
    }
    for (final detail in order.items) {
      final garment = garments.where((g) => g.id == detail.garmentTypeId).firstOrNull;
      if (garment == null) continue;
      final item = DraftItem(garment)
        ..quantity = detail.quantity < 1 ? 1 : detail.quantity
        ..price = plain(detail.unitPrice)
        ..description = detail.description;
      for (final m in detail.measurements) {
        if (m.fieldValue.trim().isNotEmpty) item.measurements[m.fieldName] = m.fieldValue.trim();
      }
      draft.items.add(item);
    }
    // The model already turned the stored photo into a full address.
    draft.photoPath = order.referenceImagePath;
    draft.originalPhoto = order.referenceImagePath;
    draft.notes = order.notes ?? '';
    draft.deliveryDate = DateTime.tryParse(order.deliveryDate)?.toLocal();
    if (draft.deliveryDate != null) {
      final d = draft.deliveryDate!;
      draft.deliveryDate = DateTime(d.year, d.month, d.day);
    }
    draft.urgent = order.priority.toUpperCase() == 'URGENT';
    draft.advance = plain(order.advanceAmount);
    if (draft.advance == '0') draft.advance = '';
    draft.discount = double.tryParse(order.discountAmount) ?? 0;
    return draft;
  }

  NewOrderDraft();

  /// A short fingerprint of everything that would be sent, to tell whether
  /// an edit changed anything.
  String get signature => [
        customer?.id,
        for (final i in items) '${i.garment.id}x${i.quantity}@${i.price}:${i.measurements}',
        photoPath,
        notes.trim(),
        deliveryDate?.toIso8601String(),
        urgent,
        advance,
      ].join('|');

  bool get isEmpty =>
      customer == null && items.isEmpty && photoPath == null && notes.isEmpty;

  double get total => items.fold(0, (sum, i) => sum + i.lineTotal);
  double get advanceValue => double.tryParse(advance) ?? 0;
  double get balance => total - advanceValue - discount;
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
      discountAmount: discount,
      notes: notes.trim().isEmpty ? null : notes.trim(),
      referenceImagePath: photoPath,
      removeReferenceImage: originalPhoto != null && photoPath == null,
      items: [
        for (final item in items)
          OrderItemInput(
            garmentTypeId: item.garment.id,
            quantity: item.quantity,
            unitPrice: item.priceValue,
            description: (item.description ?? '').trim().isEmpty ? null : item.description!.trim(),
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
