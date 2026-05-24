/// Custom exceptions thrown at the data layer.
///
/// These are caught by repository implementations and mapped to [Failure] types.

class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server exception']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache exception']);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Network exception']);
}
