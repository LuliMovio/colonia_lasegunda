import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, {this.statusCode = 500});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const _tokenKey = 'auth_token';
  String? _token;

  /// Para pedir imágenes protegidas con la sesión actual.
  Map<String, String> get encabezadoSesion =>
      _token == null ? const {} : {'Authorization': 'Bearer $_token'};

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return _token = prefs.getString(_tokenKey);
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path, {bool auth = true}) async {
    final response = await http.get(_uri(path), headers: await _headers(auth: auth));
    return _handleResponse(response);
  }

  Future<Uint8List> bajarArchivo(String url) async {
    final response = await http.get(Uri.parse(url), headers: await _headers());
    if (response.statusCode != 200) _handleResponse(response);
    return response.bodyBytes;
  }

  Future<dynamic> post(String path, Object body, {bool auth = true}) async {
    final response = await http.post(
      _uri(path),
      headers: await _headers(auth: auth),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<dynamic> put(String path, Object body, {bool auth = true}) async {
    final response = await http.put(
      _uri(path),
      headers: await _headers(auth: auth),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<dynamic> delete(String path, {bool auth = true}) async {
    final response = await http.delete(_uri(path), headers: await _headers(auth: auth));
    return _handleResponse(response);
  }

  Future<dynamic> postMultipart(
    String path, {
    required List<int> bytes,
    required String filename,
    String field = 'archivo',
    Map<String, String> fields = const {},
    bool auth = true,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }
    request.fields.addAll(fields);
    request.files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    dynamic body;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map && body['mensaje'] != null
        ? body['mensaje'].toString()
        : 'Error de servidor (${response.statusCode}).';
    throw ApiException(message, statusCode: response.statusCode);
  }
}
