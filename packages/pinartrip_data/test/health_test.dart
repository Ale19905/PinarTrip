import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinartrip_data/pinartrip_data.dart';

void main() {
  test('comprueba PostgREST con servidor local simulado', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) {
      expect(req.uri.path, '/rest/v1/');
      expect(req.headers.value('apikey'), 'sb_publishable_test');
      req.response.write('{"paths":{}}');
      req.response.close();
    });
    await HealthRepository().check(
      url: 'http://127.0.0.1:${server.port}',
      key: 'sb_publishable_test',
    );
  });
}
