import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiException implements Exception {
  final int    statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  final String? token;

  const ApiService({this.token});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> get(String path) async {
    try {
      final response = await http
          .get(Uri.parse('$kApiBaseUrl$path'), headers: _headers)
          .timeout(kRequestTimeout);
      return _parse(response);
    } on SocketException {
      throw const ApiException(0, kNetworkError);
    } on TimeoutException {
      throw const ApiException(0, kNetworkError);
    }
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$kApiBaseUrl$path'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(kRequestTimeout);
      return _parse(response);
    } on SocketException {
      throw const ApiException(0, kNetworkError);
    } on TimeoutException {
      throw const ApiException(0, kNetworkError);
    }
  }

  Map<String, dynamic> _parse(http.Response response) {
    late Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(response.statusCode, kServerError);
    }
    if (response.statusCode >= 400) {
      throw ApiException(
        response.statusCode,
        (body['message'] as String?) ?? kServerError,
      );
    }
    return body;
  }
}
