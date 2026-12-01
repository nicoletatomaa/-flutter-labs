/// Excepții aruncate de stratul Data (ApiClient / DataSource).
/// Repository-ul le prinde și le transformă în Failure.
library;

class ServerException implements Exception {
  const ServerException(this.statusCode);
  final int statusCode;

  @override
  String toString() => 'ServerException($statusCode)';
}

class NetworkException implements Exception {
  const NetworkException([this.message = '']);
  final String message;

  @override
  String toString() => 'NetworkException($message)';
}

class RequestTimeoutException implements Exception {
  const RequestTimeoutException();

  @override
  String toString() => 'RequestTimeoutException';
}

class ParsingException implements Exception {
  const ParsingException([this.message = '']);
  final String message;

  @override
  String toString() => 'ParsingException($message)';
}
