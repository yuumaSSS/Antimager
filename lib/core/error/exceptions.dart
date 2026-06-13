/// Infrastructure-level exceptions thrown by data sources.
///
/// These are caught at the repository boundary and mapped to a
/// `Failure` so the domain/presentation layers never deal with raw
/// exceptions.
class CacheException implements Exception {
  CacheException([this.message = 'A local storage error occurred.']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

/// Thrown when a remote AI call fails at the transport level.
class NetworkException implements Exception {
  NetworkException([this.message = 'Network request failed.']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when an AI provider returns a non-success response.
class AiProviderException implements Exception {
  AiProviderException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AiProviderException($statusCode): $message';
}
