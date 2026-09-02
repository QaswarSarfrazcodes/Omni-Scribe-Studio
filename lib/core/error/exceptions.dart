class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException([this.message = 'An unexpected server error occurred', this.statusCode]);
  @override
  String toString() => 'ServerException: $message (code: $statusCode)';
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Network connection unavailable']);
  @override
  String toString() => 'NetworkException: $message';
}

class AuthExceptionCustom implements Exception {
  final String message;
  const AuthExceptionCustom(this.message);
  @override
  String toString() => 'AuthExceptionCustom: $message';
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache read/write error']);
  @override
  String toString() => 'CacheException: $message';
}

class MediaValidationException implements Exception {
  final String message;
  const MediaValidationException(this.message);
  @override
  String toString() => 'MediaValidationException: $message';
}
