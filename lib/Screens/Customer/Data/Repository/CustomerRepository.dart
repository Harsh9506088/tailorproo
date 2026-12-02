import '../../../../Core/Network/api_client.dart';
import '../../../../Core/Network/api_endpoints.dart';
import '../../../../Core/Network/api_exceptions.dart';
import '../Models/CustomerModel.dart';

class CustomerRepository {
  CustomerRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<CustomerModel> addCustomer(AddCustomerRequest request) async {
    final formData = await request.toFormData();

    final response = await _apiClient.post(
      ApiEndpoints.customers,
      data: formData,
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return CustomerModel.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Failed to add customer');
  }

  Future<CustomerListResponse> getCustomers({
    required int page,
    required int limit,
    String? search,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.customers,
      query: {
        'page': page,
        'limit': limit,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return CustomerListResponse.fromJson(body);
    }

    throw ApiException(
      body['message']?.toString() ?? 'Failed to load customers',
    );
  }

  Future<CustomerModel> updateCustomer(
    int id,
    UpdateCustomerRequest request,
  ) async {
    final formData = await request.toFormData();

    final response = await _apiClient.put(
      '${ApiEndpoints.customers}/$id',
      data: formData,
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return CustomerModel.fromJson(body['data']);
    }

    throw ApiException(
      body['message']?.toString() ?? 'Failed to update customer',
    );
  }

  Future<void> deleteCustomer(int id) async {
    final response = await _apiClient.delete('${ApiEndpoints.customers}/$id');

    // Handle both a JSON body with success:true AND a bare 200/204 with
    // no body, in case the backend changes response shape later.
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
          ? (body['message']?.toString() ?? 'Failed to delete customer')
          : 'Failed to delete customer',
    );
  }

  Future<CustomerDetailModel> getCustomerById(int id) async {
    final response = await _apiClient.get('${ApiEndpoints.customers}/$id');

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return CustomerDetailModel.fromJson(body['data']);
    }

    throw ApiException(
      body['message']?.toString() ?? 'Failed to load customer',
    );
  }
}
