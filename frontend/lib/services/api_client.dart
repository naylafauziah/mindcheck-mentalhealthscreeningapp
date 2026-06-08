import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import 'api_exception.dart';

class ApiClient {
  static const Duration requestTimeout = Duration(seconds: 12);

  String? _token;

  String? get currentToken => _token;

  void setToken(String? token) {
    _token = token;
  }

  Uri _uri(String path) {
    final base = AppConfig.baseUrl.endsWith('/') ? AppConfig.baseUrl.substring(0, AppConfig.baseUrl.length - 1) : AppConfig.baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalizedPath');
  }

  Map<String, String> _headers({bool jsonBody = true}) {
    final headers = <String, String>{};
    if (jsonBody) headers['Content-Type'] = 'application/json';
    if (_token != null && _token!.isNotEmpty) headers['Authorization'] = 'Bearer $_token';
    return headers;
  }

  Future<dynamic> get(String path) async {
    try {
      final res = await http
          .get(_uri(path), headers: _headers(jsonBody: false))
          .timeout(requestTimeout);
      return _parseResponse(res);
    } on TimeoutException {
      throw ApiException(
        message: 'Koneksi timeout. Pastikan backend berjalan dan base URL benar (${AppConfig.baseUrl}).',
      );
    } on SocketException {
      throw ApiException(
        message: 'Tidak bisa terhubung ke server. Pastikan backend berjalan dan base URL benar (${AppConfig.baseUrl}).',
      );
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(_uri(path), headers: _headers(), body: jsonEncode(body))
          .timeout(requestTimeout);
      return _parseResponse(res);
    } on TimeoutException {
      throw ApiException(
        message: 'Koneksi timeout. Pastikan backend berjalan dan base URL benar (${AppConfig.baseUrl}).',
      );
    } on SocketException {
      throw ApiException(
        message: 'Tidak bisa terhubung ke server. Pastikan backend berjalan dan base URL benar (${AppConfig.baseUrl}).',
      );
    }
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .patch(_uri(path), headers: _headers(), body: jsonEncode(body))
          .timeout(requestTimeout);
      return _parseResponse(res);
    } on TimeoutException {
      throw ApiException(
        message: 'Koneksi timeout. Pastikan backend berjalan dan base URL benar (${AppConfig.baseUrl}).',
      );
    } on SocketException {
      throw ApiException(
        message: 'Tidak bisa terhubung ke server. Pastikan backend berjalan dan base URL benar (${AppConfig.baseUrl}).',
      );
    }
  }

  dynamic _parseResponse(http.Response res) {
    dynamic payload;
    if (res.body.isNotEmpty) {
      try {
        payload = jsonDecode(res.body);
      } catch (_) {
        payload = res.body;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return payload;

    final message = payload is Map && payload['message'] != null
        ? payload['message'].toString()
        : 'Request gagal (${res.statusCode})';

    throw ApiException(
      statusCode: res.statusCode,
      message: message,
      details: payload is Map ? payload.cast<String, dynamic>() : null,
    );
  }
}
