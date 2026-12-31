import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/ui/formatting/build_info/developer_info_labels.dart';

void main() {
  test('AC-4: a blank BACKEND_URL is the bundled list', () {
    for (final raw in ['', '  ']) {
      final source = BackendUri.dataSourceOf(raw);

      expect(source, const MovieDataSource.bundled(), reason: '"$raw"');
      expect(source.backendHost, isNull, reason: '"$raw"');
      expect(BackendUri.isUnset(raw), isTrue, reason: '"$raw"');
    }
  });

  test('AC-5: a backend URL with a path keeps only its host', () {
    final source = BackendUri.dataSourceOf('https://api.example.com/base/api');

    expect(source, const MovieDataSource.backend('api.example.com'));
    expect(BackendUri.isUnset('https://api.example.com/'), isFalse);
  });

  test('AC-6: userinfo never reaches the value or its label', () {
    final source = BackendUri.dataSourceOf('https://user:pw@api.example.com/');
    final label = DeveloperInfoLabels.dataSource(source);

    expect(source.backendHost, 'api.example.com');
    expect(label, 'api.example.com');
    expect(label, isNot(anyOf(contains('user'), contains('pw'))));
  });

  test('AC-7: an invalid URL throws as BackendUri.parse does', () {
    for (final raw in [
      'http://api.example.com/',
      'https://api.example.com/movies?key=1',
      'https://api.example.com/v1/',
      'not a url',
    ]) {
      expect(() => BackendUri.parse(raw), throwsArgumentError, reason: raw);
      expect(
        () => BackendUri.dataSourceOf(raw),
        throwsA(
          isA<ArgumentError>().having((e) => e.name, 'name', 'BACKEND_URL'),
        ),
        reason: raw,
      );
    }
  });

  test('AC-8: sources with the same host are equal, bundled is not', () {
    const a = MovieDataSource.backend('api.example.com');
    const b = MovieDataSource.backend('api.example.com');

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const MovieDataSource.bundled()));
    expect(a, isNot(const MovieDataSource.backend('other.example.com')));
    expect(const MovieDataSource.bundled(), const MovieDataSource.bundled());
  });
}
