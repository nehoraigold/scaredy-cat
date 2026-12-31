import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/platform_errors/platform_error_filter.dart';

/// Stands in for a browser error: a thrown value that is neither an
/// [Exception] nor an [Error].
final class _JsLikeValue {
  const _JsLikeValue();
}

void main() {
  final exceptions = <String, Object>{
    'Exception': Exception('broken'),
    'PlatformException': PlatformException(code: 'broken'),
  };
  final errors = <String, Object>{
    'StateError': StateError('bug'),
    'ArgumentError': ArgumentError('bug'),
  };

  group('AC-6: on native platforms', () {
    const filter = PlatformErrorFilter(isWeb: false);

    exceptions.forEach((name, error) {
      test('$name is expected', () => expect(filter.isExpected(error), true));
    });
    errors.forEach((name, error) {
      test('$name is a bug', () => expect(filter.isExpected(error), false));
    });
    test('a non-Exception, non-Error value is a bug', () {
      expect(filter.isExpected(const _JsLikeValue()), false);
    });
  });

  group('AC-7: on web', () {
    const filter = PlatformErrorFilter(isWeb: true);

    exceptions.forEach((name, error) {
      test('$name is expected', () => expect(filter.isExpected(error), true));
    });
    errors.forEach((name, error) {
      test('$name is a bug', () => expect(filter.isExpected(error), false));
    });
    test('a non-Exception, non-Error value is expected', () {
      expect(filter.isExpected(const _JsLikeValue()), true);
    });
  });

  group('AC-8: on web, thrown primitives are expected', () {
    const filter = PlatformErrorFilter(isWeb: true);

    for (final Object value in ['broken', 42]) {
      test('${value.runtimeType}', () {
        expect(filter.isExpected(value), true);
      });
    }
  });

  group('guard', () {
    const filter = PlatformErrorFilter(isWeb: false);
    const failure = FormatException('port failure');

    test('passes a result through', () async {
      expect(await filter.guard(() async => 7, failure), 7);
    });

    test('replaces an expected error with the failure', () async {
      await expectLater(
        filter.guard<void>(() async => throw Exception('broken'), failure),
        throwsA(same(failure)),
      );
    });

    test('lets a bug through unchanged', () async {
      final bug = StateError('bug');
      await expectLater(
        filter.guard<void>(() async => throw bug, failure),
        throwsA(same(bug)),
      );
    });
  });
}
