import '../../../../Core/Network/api_endpoints.dart';
class ProfileModel {
  const ProfileModel({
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
  final ShopModel? shop;

  // GET /auth/profile — shop nested inside the single data object
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as int,
      shopId: json['shopId'] as int,
      name: json['name']?.toString() ?? '',
      mobileNumber: json['mobileNumber']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
      shop: json['shop'] is Map<String, dynamic>
          ? ShopModel.fromJson(json['shop'] as Map<String, dynamic>)
          : null,
    );
  }

  // PUT /auth/profile — data = { user: {...}, shop: {...} }
  factory ProfileModel.fromUpdateResponse(Map<String, dynamic> data) {
    final user = data['user'] as Map<String, dynamic>;
    final shopJson = data['shop'] as Map<String, dynamic>?;

    return ProfileModel(
      id: user['id'] as int,
      shopId: (shopJson?['id'] as int?) ?? 0,
      name: user['name']?.toString() ?? '',
      mobileNumber: user['mobileNumber']?.toString() ?? '',
      role: user['role']?.toString() ?? '',
      isActive: user['isActive'] as bool? ?? true,
      shop: shopJson != null ? ShopModel.fromJson(shopJson) : null,
    );
  }
}

class ShopModel {
  const ShopModel({
    required this.id,
    required this.name,
    this.logo,
    required this.subscriptionStatus,
    this.ownerName,
    this.address,
  });

  final int id;
  final String name;
  final String? logo;
  final String subscriptionStatus;
  final String? ownerName;
  final String? address;

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      id: json['id'] as int,
      name: json['name']?.toString() ?? '',
      logo: fileUrlOrNull(json['logo']),
      subscriptionStatus: json['subscriptionStatus']?.toString() ?? '',
      ownerName: json['ownerName']?.toString(),
      address: json['address']?.toString(),
    );
  }
}