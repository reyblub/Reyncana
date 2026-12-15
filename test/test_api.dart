import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reyncana/data/reyncana_api.dart';

ReyncanaApi testApi([Map<String, List<Map<String, dynamic>>>? initial]) {
  final db = initial ?? {},
      client = MockClient((request) async {
        final parts = request.url.pathSegments,
            resource = parts.first,
            id = parts.length > 1 ? parts[1] : null;
        final rows = db.putIfAbsent(resource, () => []);
        if (request.method == 'GET')
          return http.Response(jsonEncode(rows), 200);
        if (request.method == 'DELETE') {
          rows.removeWhere((row) => row['id'] == id);
          return http.Response.bytes([], 204);
        }
        final data = jsonDecode(request.body) as Map<String, dynamic>;
        final key = id ?? (data['clientId'] as String?) ?? '$resource-${rows.length + 1}';
        rows.removeWhere((row) => row['id'] == key);
        final row = {...data, 'id': key, 'createdAt': '2026-01-01T12:00:00Z'};
        rows.add(row);
        return http.Response(jsonEncode(row), id == null ? 201 : 200);
      });
  return ReyncanaApi(client: client, base: 'http://test.invalid');
}
