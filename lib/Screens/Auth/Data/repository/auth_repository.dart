import '../../../../Core/Network/api_client.dart';
import '../../../../Core/Network/api_endpoints.dart';
import '../../../../Core/Network/api_exceptions.dart';
import '../Models/login_model.dart';
import '../Models/register_model.dart';

class AuthRepository {
  AuthRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<RegisterResponse> register(RegisterRequest request) async {
    final formData = await request.toFormData();

    final response = await _apiClient.post(
      ApiEndpoints.register,
      data: formData,
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return RegisterResponse.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Registration failed');
  }


  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: request.toJson(),
    );

    final body = response.data;
    if (body is Map<String, dynamic> && body['success'] == true) {
      return LoginResponse.fromJson(body['data']);
    }

    throw ApiException(body['message']?.toString() ?? 'Login failed');
  }


}