import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../error/exceptions.dart';

/// Wrapper peste pachetul `http`: face cererea GET, verifică status code-ul
/// și decodează corpul răspunsului din JSON într-un Map.
class ApiClient {
  ApiClient({
    http.Client? client,
    this.baseUrl = ApiConstants.baseUrl,
    this.timeout = ApiConstants.timeout,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse('$baseUrl$path');

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on http.ClientException catch (e) {
      // fără internet, DNS eșuat, conexiune închisă etc.
      throw NetworkException(e.message);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(response.statusCode);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw ParsingException(e.message);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ParsingException('Expected a JSON object');
    }
    return decoded;
  }

  void close() => _client.close();
}
