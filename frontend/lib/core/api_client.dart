import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl;
  final http.Client _client;

  ApiClient({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? _resolveBaseUrl(),
        _client = client ?? http.Client();

  static String _resolveBaseUrl() {
    if (kIsWeb) {
      return 'http://127.0.0.1:3000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator maps host machine localhost to 10.0.2.2.
      return 'http://10.0.2.2:3000';
    }

    return 'http://localhost:3000';
  }

  // Headers padrão
  Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET request
  Future<Map<String, dynamic>> getJson(
    String path, {
    String? token,
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: queryParams,
    );

    try {
      final response = await _client.get(
        uri,
        headers: _headers(token: token),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erro na requisição GET: $e');
    }
  }

  // POST request
  Future<Map<String, dynamic>> postJson(
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      final response = await _client.post(
        uri,
        headers: _headers(token: token),
        body: body != null ? jsonEncode(body) : null,
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erro na requisição POST: $e');
    }
  }

  // PUT request
  Future<Map<String, dynamic>> putJson(
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      final response = await _client.put(
        uri,
        headers: _headers(token: token),
        body: body != null ? jsonEncode(body) : null,
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erro na requisição PUT: $e');
    }
  }

  // DELETE request
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      final response = await _client.delete(
        uri,
        headers: _headers(token: token),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erro na requisição DELETE: $e');
    }
  }

  // Tratamento da resposta
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        return {'data': response.body};
      }
    } else {
      throw Exception(
        'Erro ${response.statusCode}: ${response.reasonPhrase}',
      );
    }
  }

  // Fechar o cliente
  void dispose() {
    _client.close();
  }
}