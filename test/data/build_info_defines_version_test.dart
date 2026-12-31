import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/build_info/build_info_defines.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

const _commit = 'c42f7e4';
const _builtAt = '2026-12-27T08:00:00Z';

BuildInfo _parse(String? buildName, String? buildNumber) =>
    BuildInfoDefines.parse(
      buildName: buildName,
      buildNumber: buildNumber,
      commit: _commit,
      builtAt: _builtAt,
    );

void main() {
  test('#367 AC-1: a valid name and number are both kept', () {
    final info = _parse('1.2.3', '45');

    expect(info.versionName, '1.2.3');
    expect(info.buildNumber, 45);
  });

  test('#367 AC-2: null or empty values are unknown, not an error', () {
    for (final (name, number) in [(null, null), ('', '')]) {
      final info = _parse(name, number);
      expect(info.versionName, isNull, reason: '$name');
      expect(info.buildNumber, isNull, reason: '$number');
    }
  });

  test('#367 AC-3: an invalid number keeps the valid name', () {
    final info = _parse('1.0.0', 'x');

    expect(info.versionName, '1.0.0');
    expect(info.buildNumber, isNull);
  });

  test('#367 AC-4: an invalid name keeps the valid number', () {
    for (final name in ['abc', '1.0', '1.0.0+1', ' 1.0.0 ']) {
      final info = _parse(name, '7');
      expect(info.versionName, isNull, reason: name);
      expect(info.buildNumber, 7, reason: name);
    }
  });

  test('#367 AC-5: a number that is not a whole int is unknown', () {
    final tooLarge = '9' * 30;
    for (final number in ['-1', '1.5', ' 3', '1e3', '', tooLarge]) {
      final info = _parse('1.0.0', number);
      expect(info.buildNumber, isNull, reason: number);
      expect(info.versionName, '1.0.0', reason: number);
    }
  });

  test('#367 AC-6: build number 0 is a real number', () {
    expect(_parse('1.0.0', '0').buildNumber, 0);
  });

  test('#367 AC-7: commit and build time ignore the version fields', () {
    for (final (name, number) in [(null, null), ('abc', 'x'), ('1.0.0', '1')]) {
      final info = _parse(name, number);
      expect(info.commit, _commit, reason: '$name+$number');
      expect(info.builtAt, DateTime.utc(2026, 12, 27, 8));
    }
  });
}
