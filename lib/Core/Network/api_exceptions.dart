class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  @override
  String toString() => message;
}

ApiException handleDioError(dynamic e) {
  // Import kept generic so this file has no hard Dio dependency leak issues
  try {
    final response = e.response;
    if (response != null) {
      final data = response.data;
      String message = 'Something went wrong. Please try again.';

      if (data is Map<String, dynamic>) {
        message = data['message']?.toString() ?? message;
      }

      return ApiException(message, statusCode: response.statusCode);
    }

    final type = e.type.toString();
    if (type.contains('connectionTimeout') ||
        type.contains('sendTimeout') ||
        type.contains('receiveTimeout')) {
      return ApiException('Connection timeout. Please check your internet.');
    }
    if (type.contains('connectionError')) {
      return ApiException('No internet connection.');
    }
    return ApiException('Unexpected error occurred. Please try again.');
  } catch (_) {
    return ApiException('Something went wrong. Please try again.');
  }
}