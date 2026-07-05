/// Thrown when the API call fails due to network issues
/// (no internet, timeout, DNS failure, etc.)
class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'No internet connection. Please check your network.']);

  @override
  String toString() => message;
}

/// Thrown when the server responds with a non-200 status code
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  ServerException([this.message = 'Something went wrong on the server.', this.statusCode]);

  @override
  String toString() => message;
}

/// Thrown when the response body can't be parsed into our models
class ParsingException implements Exception {
  final String message;
  ParsingException([this.message = 'Failed to parse server response.']);

  @override
  String toString() => message;
}
