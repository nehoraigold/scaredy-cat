import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';

Matcher _rejectedAsAddressOnly() => throwsA(
  isA<ArgumentError>().having(
    (error) => '${error.name} ${error.message}',
    'name and message',
    allOf(contains('BACKEND_URL'), contains('only the backend address')),
  ),
);

void main() {
  test('AC-4, AC-1a: keeps an https host and ends the path in a slash', () {
    for (final raw in ['https://api.example.com', 'https://api.example.com/']) {
      final uri = BackendUri.parse(raw);

      expect(uri.scheme, 'https', reason: raw);
      expect(uri.host, 'api.example.com', reason: raw);
      expect(uri.path, '/', reason: raw);
    }
  });

  test('AC-5: resolves under a base path with or without a slash', () {
    for (final raw in [
      'https://api.example.com/api',
      'https://api.example.com/api/',
    ]) {
      expect(
        BackendUri.parse(raw).resolve('v1/movies').toString(),
        'https://api.example.com/api/v1/movies',
        reason: raw,
      );
    }
  });

  test('AC-1b: rejects a URL that ends in an API version', () {
    const versioned = [
      'https://h.example/v1',
      'https://h.example/v1/',
      'https://h.example/api/v1/',
      'https://h.example/v2',
      'https://h.example/v10',
    ];
    for (final raw in versioned) {
      expect(
        () => BackendUri.parse(raw),
        _rejectedAsAddressOnly(),
        reason: raw,
      );
    }
  });

  test('AC-1c: allows a path that only looks like a version', () {
    const allowed = [
      'https://h.example/api/',
      'https://h.example/v1x/',
      'https://h.example/video/',
      'https://h.example/v1/api/',
    ];
    for (final raw in allowed) {
      expect(BackendUri.parse(raw).path, endsWith('/'), reason: raw);
    }
  });

  test('AC-6: an unset value throws an ArgumentError naming BACKEND_URL', () {
    expect(
      () => BackendUri.parse(''),
      throwsA(
        isA<ArgumentError>().having(
          (error) => '${error.name} ${error.message}',
          'name and message',
          contains('BACKEND_URL'),
        ),
      ),
    );
  });

  test(
    'AC-7, AC-1d: rejects non-https, relative, hostless, query, fragment',
    () {
      const invalid = [
        'http://api.example.com',
        '/movies',
        'api.example.com',
        'https://',
        'https://api.example.com/?key=value',
        'https://api.example.com/#top',
      ];
      for (final raw in invalid) {
        expect(() => BackendUri.parse(raw), throwsArgumentError, reason: raw);
      }
    },
  );
}
