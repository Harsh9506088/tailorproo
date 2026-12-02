// -------------------- REQUEST --------------------
class LoginRequest {
  LoginRequest({
    required this.mobileNumber,
    required this.password,
    this.fcmToken,
  });

  final String mobileNumber;
  final String password;
  final String? fcmToken;

  Map<String, dynamic> toJson() => {
    'mobileNumber': mobileNumber,
    'password': password,
    if (fcmToken != null && fcmToken!.trim().isNotEmpty) 'fcmToken': fcmToken,
  };
}

// -------------------- RESPONSE --------------------
class LoginResponse {
  LoginResponse({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final LoginUserModel user;
  final String accessToken;
  final String refreshToken;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      user: LoginUserModel.fromJson(json['user']),
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
    );
  }
}

class LoginUserModel {
  LoginUserModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.mobileNumber,
    required this.role,
    required this.isActive,
    this.shop,
  });

  final int id;
  final int shopId;
  final String name;
  final String mobileNumber;
  final String role;
  final bool isActive;
  final LoginShopModel? shop;

  factory LoginUserModel.fromJson(Map<String, dynamic> json) {
    return LoginUserModel(
      id: json['id'],
      shopId: json['shopId'],
      name: json['name'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      role: json['role'] ?? '',
      isActive: json['isActive'] ?? false,
      shop: json['shop'] != null
          ? LoginShopModel.fromJson(json['shop'])
          : null,
    );
  }
}

class LoginShopModel {
  LoginShopModel({
    required this.id,
    required this.name,
    required this.subscriptionStatus,
  });

  final int id;
  final String name;
  final String subscriptionStatus;

  factory LoginShopModel.fromJson(Map<String, dynamic> json) {
    return LoginShopModel(
      id: json['id'],
      name: json['name'] ?? '',
      subscriptionStatus: json['subscriptionStatus'] ?? '',
    );
  }
}