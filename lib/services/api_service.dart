import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../utils/exceptions.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  final http.Client _client;

  // Allows injecting a mock client for unit testing
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<User>> fetchUsers() async {
    final uri = Uri.parse('$_baseUrl/users');

    try {
      final response = await _client.get(uri).timeout(
            const Duration(seconds: 15),
          );

      if (response.statusCode == 200) {
        try {
          final List<dynamic> jsonList = jsonDecode(response.body);
          return jsonList.map((json) => User.fromJson(json)).toList();
        } catch (e) {
          throw ParsingException();
        }
      } else {
        throw ServerException(
          'Server returned an error.',
          response.statusCode,
        );
      }
    } on SocketException {
      throw NetworkException();
    } on HttpException {
      throw NetworkException();
    } on FormatException {
      throw ParsingException();
    } catch (e) {
      // Re-throw known exceptions, wrap anything unexpected
      if (e is NetworkException || e is ServerException || e is ParsingException) {
        rethrow;
      }
      throw NetworkException('Unexpected error: ${e.toString()}');
    }
  }

  void dispose() {
    _client.close();
  }
}
