import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';

import '../../../../Core/Network/api_client.dart';
import '../../../../Core/Network/api_endpoints.dart';
import '../../../../Core/Network/api_exceptions.dart';
import '../Models/OrderModel.dart';

class OrderRepository {
  OrderRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<OrderModel> createOrder(CreateOrderRequest request) async {
    final response = await _apiClient.post(
      ApiEndpoints.orders,
      data: await _orderFormData(request),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to create order');
  }

  Future<FormData> _quickFormData(QuickOrderRequest request) async {
    return FormData.fromMap({
      'customerId': request.customerId.toString(),
      'deliveryDate': request.deliveryDate.toIso8601String(),
      'promisedDate': (request.promisedDate ?? request.deliveryDate)
          .toIso8601String(),
      'totalAmount': request.totalAmount.toString(),
      'advanceAmount': request.advanceAmount.toString(),
      'discountAmount': request.discountAmount.toString(),
      if (request.notes != null) 'notes': request.notes,
      if (request.imagePath != null)
        'image': await MultipartFile.fromFile(
          request.imagePath!,
          filename: request.imagePath!.split(RegExp(r'[\\/]')).last,
        ),
    });
  }

  // Backend contract: multipart, items = JSON string, photo = 'image' file.
  Future<FormData> _orderFormData(CreateOrderRequest r) async {
    final path = r.referenceImagePath;
    final hasLocalImage =
        path != null && path.isNotEmpty && !path.startsWith('http');

    return FormData.fromMap({
      'customerId': r.customerId.toString(),
      // 0 = the garment has no measurement template; the server takes none.
      if (r.templateId > 0) 'templateId': r.templateId.toString(),
      'priority': r.priority,
      'deliveryDate': r.deliveryDate.toIso8601String(),
      'promisedDate':
      (r.promisedDate ?? r.deliveryDate).toIso8601String(),
      'totalAmount': r.totalAmount.toString(),
      'advanceAmount': r.advanceAmount.toString(),
      'discountAmount': r.discountAmount.toString(),
      if (r.notes != null) 'notes': r.notes,
      'items': jsonEncode(r.items.map((i) => i.toJson()).toList()),
      if (r.removeReferenceImage && !hasLocalImage) 'removeReferenceImage': 'true',
      if (hasLocalImage)
        'image': await MultipartFile.fromFile(
          path,
          filename: path.split(RegExp(r'[\\/]')).last,
        ),
    });
  }

  Future<OrderModel> createQuickOrder(QuickOrderRequest request) async {
    final response = await _apiClient.post(
      '${ApiEndpoints.orders}/order-quick',
      data: await _quickFormData(request),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderModel.fromJson(body['data']);
    }
    throw ApiException(
      body is Map<String, dynamic>
          ? (body['message']?.toString() ?? 'Failed to create quick order')
          : 'Failed to create quick order',
    );
  }

  Future<OrderDetailModel> updateQuickOrder(
    int id,
    QuickOrderRequest request,
  ) async {
    final response = await _apiClient.put(
      '${ApiEndpoints.orders}/order-quick/$id',
      data: await _quickFormData(request),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderDetailModel.fromJson(body['data']);
    }
    throw ApiException(
      body is Map<String, dynamic>
          ? (body['message']?.toString() ?? 'Failed to update quick order')
          : 'Failed to update quick order',
    );
  }

  Future<OrderListResponse> getOrders({
    required int page,
    required int limit,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final query = <String, dynamic>{'page': page, 'limit': limit};

    if (status != null && status.isNotEmpty) query['status'] = status;
    if (startDate != null) {
      query['startDate'] =
          '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
    }
    if (endDate != null) {
      query['endDate'] =
          '${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';
    }

    final response = await _apiClient.get(ApiEndpoints.orders, query: query);

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderListResponse.fromJson(body);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to load orders');
  }

  Future<OrderDetailModel> updateOrder(
    int id,
    CreateOrderRequest request,
  ) async {
    final response = await _apiClient.put(
      '${ApiEndpoints.orders}/$id',
      data: await _orderFormData(request),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderDetailModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to update order');
  }

  Future<OrderDetailModel> getOrderById(int id) async {
    final response = await _apiClient.get('${ApiEndpoints.orders}/$id');

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderDetailModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to load order');
  }

  Future<void> deleteOrder(int id) async {
    final response = await _apiClient.delete('${ApiEndpoints.orders}/$id');

    if (response.statusCode == 200 || response.statusCode == 204) {
      final body = response.data;
      if (body == null ||
          (body is Map<String, dynamic> && body['success'] == true)) {
        return;
      }
    }

    final body = response.data;
    throw ApiException(
      body is Map<String, dynamic>
          ? (body['message']?.toString() ?? 'Failed to delete order')
          : 'Failed to delete order',
    );
  }

  Future<Uint8List> getMeasurementPdf(int orderId) async {
    try {
      final response = await _apiClient.getBytes(
        '${ApiEndpoints.orders}/$orderId/measurement-pdf',
      );
      return Uint8List.fromList(response.data as List<int>);
    } catch (_) {
      throw ApiException('Failed to fetch measurement PDF');
    }
  }

  /// Money taken after booking, at any point before or after hand-over:
  /// it moves from the balance to what's been paid.
  Future<void> recordPayment(int orderId, double amount, {String method = 'CASH'}) async {
    final response = await _apiClient.post(
      ApiEndpoints.payments,
      data: {'orderId': orderId, 'amount': amount, 'paymentMethod': method, 'paymentType': 'BALANCE'},
    );
    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) return;
    throw ApiException(
      body is Map<String, dynamic> ? (body['message']?.toString() ?? 'Failed to save payment') : 'Failed to save payment',
    );
  }

  Future<OrderDetailModel> updateOrderStatus(
    int id,
    String status, {
    double? amount,
  }) async {
    final response = await _apiClient.patch(
      '${ApiEndpoints.orders}/$id/status',
      data: {
        'status': status,
        if (amount != null) 'amount': amount,
      },
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return OrderDetailModel.fromJson(body['data']);
    }

    throw ApiException(
      body is Map<String, dynamic>
          ? (body['message']?.toString() ?? 'Failed to update status')
          : 'Failed to update status',
    );
  }

  Future<MeasurementHistoryResponse> getMeasurementHistory({
    required int customerId,
    int? templateId,
    int limit = 20,
  }) async {
    final response = await _apiClient.get(
      '${ApiEndpoints.orders}/measurements/history',
      query: {
        'customerId': customerId,
        if (templateId != null) 'templateId': templateId,
        'limit': limit,
      },
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return MeasurementHistoryResponse.fromJson(body['data']);
    }

    throw ApiException(
      body is Map<String, dynamic>
          ? (body['message']?.toString() ??
                'Failed to load measurement history')
          : 'Failed to load measurement history',
    );
  }
}
