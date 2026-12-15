import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_config.dart';

import 'dart:math';

String draftKey() {
  final r = Random.secure();
  return List.generate(
    16,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

class ApiException implements Exception {
  const ApiException(this.message, {this.status});
  final int? status;
  final String message;

  @override
  String toString() => message;
}

class ReyncanaApi {
  ReyncanaApi({http.Client? client, String? base, this.token})
    : _base = Uri.parse(base ?? ApiConfig.baseUrl),
      _client = client ?? http.Client();
  final Future<String?> Function()? token;

  String get endpoint => _base.toString();
  final Uri _base;
  final http.Client _client;

  Future<dynamic> _request(
    String method,
    String resource, {
    String? id,
    String? key,
    Map<String, dynamic>? body,
  }) async {
    final baseSegments = _base.pathSegments.where((part) => part.isNotEmpty);
    final uri = _base.replace(pathSegments: [...baseSegments, resource, ?id]);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    final access = await token?.call();
    request.headers.addAll({
      'X-UTC-Offset': DateTime.now().timeZoneOffset.inMinutes.toString(),
      if (access != null) 'Authorization': 'Bearer $access',
      'Idempotency-Key': ?key,
    });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
      final status = response.statusCode;
      if (status == 204) return null;
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (status < 200 || status >= 300) {
        throw ApiException(
          data is Map && data['message'] is String
              ? data['message'] as String
              : 'Request failed ($status). Try again.',
          status: status,
        );
      }
      return data;
    } on TimeoutException {
      throw const ApiException('The server timed out. Your local records are available.');
    } on http.ClientException {
      throw const ApiException(
        'The server is offline. Changes stay on this device until sync resumes.',
      );
    } on FormatException {
      throw const ApiException(
        'Unexpected API response. Check the server address.',
      );
    }
  }

  static const resources = ['workout-sessions', 'journal-entries', 'activities',
    'calendar-plans', 'daily-step-totals', 'body-weights'];

  Future<Map<String, List<Map<String, dynamic>>>> snapshot() async {
    final entries = await Future.wait(resources.map((path) async {
      final data = await _request('GET', path) as List;
      return MapEntry(path, data.cast<Map<String, dynamic>>());
    }));
    return Map.fromEntries(entries);
  }

  Future<Map<String, dynamic>?> write(String method, String path, String id,
      Map<String, dynamic> body, String key) async {
    try {
      final result = await _request(method, path, id: method == 'POST' ? null : id,
          key: key, body: method == 'DELETE' ? null : {
            ...body, if (method == 'POST') 'clientId': id,
          });
      return result as Map<String, dynamic>?;
    } on ApiException catch (error) {
      if (method == 'DELETE' && error.status == 404) return null;
      rethrow;
    }
  }

  void close() => _client.close();
}
