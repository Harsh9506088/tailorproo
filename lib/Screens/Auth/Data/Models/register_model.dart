import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../Core/Network/api_endpoints.dart';

// -------------------- REQUEST --------------------
class RegisterRequest {
  RegisterRequest({
    required this.shopName,
    required this.ownerName,
    required this.mobileNumber,
    required this.password,
    required this.confirmPassword,
    required this.address,
    this.shopLogo,
    this.fcmToken,
  });

  final String shopName;
  final String ownerName;
  final String mobileNumber;
  final String password;
  final String confirmPassword;
  final String address;
  final File? shopLogo;
  final String? fcmToken;

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'shopName': shopName,
      'ownerName': ownerName,
      'mobileNumber': mobileNumber,
      'password': password,
      'confirmPassword': confirmPassword,
      'address': address,
    };

    if (fcmToken != null && fcmToken!.trim().isNotEmpty) {
      map['fcmToken'] = fcmToken;
    }

    if (shopLogo != null) {
      final fileName = shopLogo!.path.split('/').last;
      map['shopLogo'] = await MultipartFile.fromFile(
        shopLogo!.path,
        filename: fileName,
      );
    }

    return FormData.fromMap(map);
  }
}

// -------------------- RESPONSE --------------------
class RegisterResponse {
  RegisterResponse({
    required this.user,
    required this.shop,
    required this.accessToken,
    required this.refreshToken,
  });

  final UserModel user;
  final ShopModel shop;
  final String accessToken;
  final String refreshToken;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      user: UserModel.fromJson(json['user']),
      shop: ShopModel.fromJson(json['shop']),
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
    );
  }
}

class UserModel {
  UserModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.mobileNumber,
    required this.role,
    required this.isActive,
  });

  final int id;
  final int shopId;
  final String name;
  final String mobileNumber;
  final String role;
  final bool isActive;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      shopId: json['shopId'],
      name: json['name'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      role: json['role'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }
}

class ShopModel {
  ShopModel({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.mobileNumber,
    required this.address,
    this.logo,
    required this.subscriptionStatus,
  });

  final int id;
  final String name;
  final String ownerName;
  final String mobileNumber;
  final String address;
  final String? logo;
  final String subscriptionStatus;

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      id: json['id'],
      name: json['name'] ?? '',
      ownerName: json['ownerName'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      address: json['address'] ?? '',
      logo: fileUrlOrNull(json['logo']),
      subscriptionStatus: json['subscriptionStatus'] ?? '',
    );
  }
}