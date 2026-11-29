import 'dart:convert';

import '../errors/api_exception.dart';
import '../server/mock_carex_server.dart';

abstract interface class CarexApiClient {
  Future<Map<String, dynamic>> get(String path);
}

class MockCarexApiClient implements CarexApiClient {
  MockCarexApiClient({MockCarexServer? server})
    : _server = server ?? MockCarexServer();

  final MockCarexServer _server;

  @override
  Future<Map<String, dynamic>> get(String path) async {
    final response = await _server.handle(method: 'GET', path: path);

    if (!response.isSuccess) {
      throw ApiException(
        message: 'GET $path failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object body');
      }
      return decoded;
    } on FormatException catch (error) {
      throw ApiException(
        message: 'Malformed response from $path: ${error.message}',
      );
    }
  }
}
