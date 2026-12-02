class ApiEndpoints {
  ApiEndpoints._();

  /// Override for local testing:
  ///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5050/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://tailorpro-backend-287588540657.asia-south1.run.app/api/v1',
  );

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String profile = '/auth/profile';
  static const String customers = '/customers';
  static const String garments = '/garments';
  static const String templates = '/templates';
  static const String orders = '/orders';
  static const String quickOrders = '/order-quick';

  // Home
  static const String homeStats = '/dashboard/stats';

  // Root host — baseUrl minus the trailing /api/v1, for static/uploaded files.
  static String get fileBaseUrl {
    const suffix = '/api/v1';
    return baseUrl.endsWith(suffix)
        ? baseUrl.substring(0, baseUrl.length - suffix.length)
        : baseUrl;
  }

  /// Turns a possibly-relative path returned by the API (e.g.
  /// "/uploads/orders/xyz.jpg") into an absolute URL. Already-absolute
  /// URLs (http/https) are returned unchanged.
  static String resolveFileUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return '$fileBaseUrl$normalizedPath';
  }
}