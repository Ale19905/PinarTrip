import 'package:flutter_test/flutter_test.dart';
import 'package:pinartrip_domain/pinartrip_domain.dart';

void main() {
  test('solo admite host local y clave pública', () {
    expect(
      () => LocalBackend('http://example.com', 'sb_publishable_test'),
      throwsFormatException,
    );
    expect(() => LocalBackend('http://localhost', ''), throwsFormatException);
    expect(
      LocalBackend(
        'http://10.0.2.2:54321',
        'sb_publishable_test',
      ).endpoint.path,
      '/rest/v1/',
    );
  });
}
