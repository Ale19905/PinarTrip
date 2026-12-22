import 'dart:convert';
import 'dart:io';

import 'package:pinartrip_domain/pinartrip_domain.dart';

class HealthRepository {
  Future<void> check({
    String url = const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'http://10.0.2.2:54321',
    ),
    String key = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  }) async {
    final config = LocalBackend(url, key);
    final client = HttpClient();
    try {
      await _probe(client, config).timeout(const Duration(seconds: 5));
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _probe(HttpClient client, LocalBackend config) async {
    final request = await client.getUrl(config.endpoint);
    request.followRedirects = false;
    request.headers.set('apikey', config.key);
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    final schema = jsonDecode(await utf8.decoder.bind(response).join());
    if (schema is! Map || schema['paths'] is! Map) {
      throw const HttpException('Respuesta inesperada');
    }
  }
}
