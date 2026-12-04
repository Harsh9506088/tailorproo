import 'dart:io';
import 'package:dio/dio.dart';

import '../../../../Core/Network/api_client.dart';
import '../../../../Core/Session/SessionManager.dart';
import '../../../../Core/Network/api_endpoints.dart';
import '../../../../Core/Network/api_exceptions.dart';
import '../Model/ProfileModel.dart';

class ProfileRepository {
  ProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ProfileModel> getProfile() async {
    final response = await _apiClient.get(ApiEndpoints.profile);
    final data = response.data;

    if (data is Map<String, dynamic> && data['success'] == true) {
      return ProfileModel.fromJson(data['data'] as Map<String, dynamic>);
    }

    throw ApiException(
      (data is Map<String, dynamic> ? data['message']?.toString() : null) ??
          'Failed to fetch profile',
    );
  }

  Future<ProfileModel> updateProfile({
    required String name,
    required String mobileNumber,
    String? password,
    String? confirmPassword,
    String? shopName,
    String? shopAddress,
    File? shopLogo,
  }) async {
    final map = <String, dynamic>{
      'name': name,
      'mobileNumber': mobileNumber,
    };

    if (password != null && password.isNotEmpty) {
      map['password'] = password;
    }
    if (confirmPassword != null && confirmPassword.isNotEmpty) {
      map['confirmPassword'] = confirmPassword;
    }
    if (shopName != null && shopName.isNotEmpty) {
      map['shopName'] = shopName;
    }
    if (shopAddress != null && shopAddress.isNotEmpty) {
      map['shopAddress'] = shopAddress;
    }
    if (shopLogo != null) {
      map['shopLogo'] = await MultipartFile.fromFile(
        shopLogo.path,
        filename: shopLogo.path.split('/').last,
      );
    }

    final formData = FormData.fromMap(map);

    final response = await _apiClient.put(ApiEndpoints.profile, data: formData);
    final data = response.data;

    if (data is Map<String, dynamic> && data['success'] == true) {
      final body = data['data'] as Map<String, dynamic>;
      // A new password cancels older sessions; the server sends this phone
      // fresh tokens so it stays signed in.
      if (body['accessToken'] is String && body['refreshToken'] is String) {
        await SessionManager.saveTokens(body['accessToken'] as String, body['refreshToken'] as String);
      }
      return ProfileModel.fromUpdateResponse(body);
    }

    throw ApiException(
      (data is Map<String, dynamic> ? data['message']?.toString() : null) ??
          'Failed to update profile',
    );
  }
}