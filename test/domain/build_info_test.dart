import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

final _full = BuildInfo(
  versionName: '0.0.1',
  buildNumber: 1,
  commit: 'c42f7e4',
  builtAt: DateTime.utc(2026, 12, 27, 8),
);

void main() {
  test('unknown has every field null', () {
    expect(BuildInfo.unknown.versionName, isNull);
    expect(BuildInfo.unknown.buildNumber, isNull);
    expect(BuildInfo.unknown.commit, isNull);
    expect(BuildInfo.unknown.builtAt, isNull);
  });

  test('two stamps with the same fields are equal, with equal hashes', () {
    final copy = BuildInfo(
      versionName: '0.0.1',
      buildNumber: 1,
      commit: 'c42f7e4',
      builtAt: DateTime.utc(2026, 12, 27, 8),
    );

    expect(copy, _full);
    expect(copy.hashCode, _full.hashCode);
  });

  test('a stamp that differs in any field is not equal', () {
    expect(_full, isNot(BuildInfo.unknown));
    expect(
      const BuildInfo(versionName: '0.0.1', buildNumber: 2),
      isNot(const BuildInfo(versionName: '0.0.1', buildNumber: 1)),
    );
  });
}
