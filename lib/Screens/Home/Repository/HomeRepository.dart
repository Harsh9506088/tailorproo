import '../../../Core/Network/api_client.dart';
import '../../../Core/Network/api_endpoints.dart';

import '../Data/Models/HomeModel.dart';

class HomeRepository {
  final ApiClient _apiClient;

  HomeRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<HomeStats> getHomeStats() async {
    final response = await _apiClient.get(ApiEndpoints.homeStats);

    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message']?.toString() ?? 'Failed to load dashboard stats');
    }

    final data = (body['data'] as Map).cast<String, dynamic>();
    return HomeStats.fromJson(data);
  }
}