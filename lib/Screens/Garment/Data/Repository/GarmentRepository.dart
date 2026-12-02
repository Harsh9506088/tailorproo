import '../../../../Core/Network/api_client.dart';
import '../../../../Core/Network/api_endpoints.dart';
import '../../../../Core/Network/api_exceptions.dart';
import '../Models/GarmentModel.dart';
import '../Models/TemplateModel.dart';

class GarmentRepository {
  GarmentRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<GarmentModel> createGarment(CreateGarmentRequest request) async {
    final response = await _apiClient.post(
      ApiEndpoints.garments,
      data: request.toJson(),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return GarmentModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to create category');
  }

  /// Adds Shirt, Pant, Kurta and the other common garments, with their
  /// measurements, to a shop that doesn't have them yet.
  Future<void> addStarterGarments() async {
    final response = await _apiClient.post('${ApiEndpoints.garments}/starter');
    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) return;
    throw ApiException(body is Map<String, dynamic>
        ? (body['message']?.toString() ?? 'Failed to add garments')
        : 'Failed to add garments');
  }

  Future<GarmentListResponse> getGarments({
    required int page,
    required int limit,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.garments,
      query: {'page': page, 'limit': limit},
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return GarmentListResponse.fromJson(body);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to load categories');
  }

  Future<GarmentModel> updateGarment(int id, UpdateGarmentRequest request) async {
    final response = await _apiClient.put(
      '${ApiEndpoints.garments}/$id',
      data: request.toJson(),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return GarmentModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to update category');
  }

  Future<void> deleteGarment(int id) async {
    final response = await _apiClient.delete('${ApiEndpoints.garments}/$id');

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return;
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to delete category');
  }

  Future<TemplateModel> createTemplate(CreateTemplateRequest request) async {
    final response = await _apiClient.post(
      ApiEndpoints.templates,
      data: request.toJson(),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return TemplateModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to create template');
  }

  Future<void> deleteTemplate(int id) async {
    final response = await _apiClient.delete('${ApiEndpoints.templates}/$id');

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
          ? (body['message']?.toString() ?? 'Failed to delete template')
          : 'Failed to delete template',
    );
  }

}