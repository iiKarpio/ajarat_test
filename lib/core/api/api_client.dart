import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const Duration _timeout = Duration(seconds: 15);

  // ---------------------------------------------------------------------------
  // HEADERS
  // ---------------------------------------------------------------------------
  Future<Map<String, String>> _getHeaders({bool json = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final headers = <String, String>{'Accept': 'application/json'};

    if (json) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // ---------------------------------------------------------------------------
  // GET
  // ---------------------------------------------------------------------------
  Future<dynamic> get(String url) async {
    final headers = await _getHeaders();
    _log('GET', url);

    try {
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(_timeout);

      return _processResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out');
    } on SocketException {
      throw Exception('No internet connection');
    }
  }

  // ---------------------------------------------------------------------------
  // POST (JSON)
  // ---------------------------------------------------------------------------
  Future<dynamic> post(String url, Map<String, dynamic> body) async {
    final headers = await _getHeaders();
    _log('POST', url, body);

    try {
      final response = await http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);

      return _processResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out');
    } on SocketException {
      throw Exception('No internet connection');
    }
  }

  // ---------------------------------------------------------------------------
  // MULTIPART
  // ---------------------------------------------------------------------------
  Future<dynamic> postMultipart(
    String url,
    Map<String, String> fields,
    Map<String, File> files,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers['Accept'] = 'application/json';

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields.addAll(fields);

    for (final entry in files.entries) {
      if (entry.value.existsSync()) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value.path),
        );
      }
    }

    try {
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      return _processResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out');
    } on SocketException {
      throw Exception('No internet connection');
    }
  }

  // ---------------------------------------------------------------------------
  // PUT
  // ---------------------------------------------------------------------------
  Future<dynamic> put(String url, Map<String, dynamic> body) async {
    final headers = await _getHeaders();
    _log('PUT', url, body);

    try {
      final response = await http
          .put(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);

      return _processResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out');
    } on SocketException {
      throw Exception('No internet connection');
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------
  Future<dynamic> delete(String url) async {
    final headers = await _getHeaders();
    _log('DELETE', url);

    try {
      final response = await http
          .delete(Uri.parse(url), headers: headers)
          .timeout(_timeout);

      return _processResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out');
    } on SocketException {
      throw Exception('No internet connection');
    }
  }

  // ---------------------------------------------------------------------------
  // RESPONSE HANDLER
  // ---------------------------------------------------------------------------
  dynamic _processResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = utf8.decode(response.bodyBytes);

    print('STATUS: $statusCode');
    print('BODY: $body');

    if (statusCode >= 200 && statusCode < 300) {
      if (body.isEmpty) return {};
      return jsonDecode(body);
    }

    String message = 'Request failed ($statusCode)';

    try {
      final decoded = jsonDecode(body);
      message = decoded['message'] ?? decoded['error'] ?? message;
    } catch (_) {}

    throw Exception(message);
  }

  // ---------------------------------------------------------------------------
  // LOGGING
  // ---------------------------------------------------------------------------
  void _log(String method, String url, [Map<String, dynamic>? body]) {
    print('------------------------------');
    print('$method $url');
    if (body != null) print('BODY: $body');
    print('------------------------------');
  }
}
