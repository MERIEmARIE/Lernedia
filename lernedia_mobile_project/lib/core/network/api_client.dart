import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';

class ApiClient {
  static const String _tokenKey = 'auth_token';

  Future<void> saveToken(String token) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_tokenKey);
  }

  Future<void> clearToken() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
  }

  Future<Map<String, String>> _headers({bool authenticated = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = await getToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Token $token';
      }
    }

    return headers;
  }

  Future<http.Response> get(String path, {bool authenticated = true}) async {
    return http.get(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(authenticated: authenticated),
    );
  }

  Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    return http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(authenticated: authenticated),
      body: jsonEncode(body ?? {}),
    );
  }

  Future<http.Response> put(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    return http.put(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
  }

  Future<http.Response> patch(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    return http.patch(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
  }

  Future<http.Response> delete(String path) async {
    return http.delete(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(),
    );
  }

  Map<String, dynamic> decodeResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {'data': decoded};
  }

  String errorMessage(http.Response response) {
    try {
      final data = decodeResponse(response);

      final error = data['error'] ?? data['detail'];

      if (error != null) {
        return _formatError(error);
      }

      final messages = <String>[];

      for (final entry in data.entries) {
        final message = _formatError(entry.value);

        if (message.isNotEmpty) {
          messages.add('${entry.key}: $message');
        }
      }

      if (messages.isNotEmpty) {
        return messages.join('\n');
      }

      return 'Request failed (${response.statusCode}).';
    } catch (_) {
      return 'Unable to communicate with the server '
          '(HTTP ${response.statusCode}).';
    }
  }

  String _formatError(dynamic value) {
    if (value == null) return '';

    if (value is String) return value;

    if (value is List) {
      return value.map(_formatError).where((e) => e.isNotEmpty).join(', ');
    }

    if (value is Map) {
      return value.entries
          .map((entry) => '${entry.key}: ${_formatError(entry.value)}')
          .where((entry) => !entry.endsWith(': '))
          .join(', ');
    }

    return value.toString();
  }
}
