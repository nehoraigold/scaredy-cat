import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/build_info/build_info_defines.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

const _commit = 'c42f7e4';
const _builtAt = '2026-12-27T08:00:00Z';

BuildInfo _parse({
  String? buildName = '0.0.1',
  String? buildNumber = '1',
  String commit = _commit,
  String builtAt = _builtAt,
}) => BuildInfoDefines.parse(
  buildName: buildName,
  buildNumber: buildNumber,
  commit: commit,
  builtAt: builtAt,
);

void main() {
  test('AC-1: parses a full, valid stamp', () {
    final info = _parse();

    expect(info.versionName, '0.0.1');
    expect(info.buildNumber, 1);
    expect(info.commit, 'c42f7e4');
    expect(info.builtAt, DateTime.utc(2026, 12, 27, 8));
    expect(info.builtAt!.isUtc, isTrue);
  });

  test('AC-2: an unset stamp is BuildInfo.unknown', () {
    expect(
      _parse(buildName: null, buildNumber: null, commit: '', builtAt: ''),
      BuildInfo.unknown,
    );
  });

  test('AC-4: an invalid commit is null and keeps the other fields', () {
    for (final commit in [
      'c42f7e',
      'C42F7E4',
      'zzzzzzz',
      'a' * 41,
      'c42f7e4; DROP',
    ]) {
      final info = _parse(commit: commit);
      expect(info.commit, isNull, reason: commit);
      expect(info.versionName, '0.0.1', reason: commit);
      expect(info.builtAt, isNotNull, reason: commit);
    }
  });

  test('AC-4: an invalid build time is null and keeps the other fields', () {
    for (final builtAt in [
      'yesterday',
      '2026-12-27T08:00:00',
      '2026-12-27T08:00:00+02:00',
      '2026-13-40T00:00:00Z',
      '2026-02-30T00:00:00Z',
      '2026-12-27T24:00:00Z',
    ]) {
      final info = _parse(builtAt: builtAt);
      expect(info.builtAt, isNull, reason: builtAt);
      expect(info.versionName, '0.0.1', reason: builtAt);
      expect(info.commit, _commit, reason: builtAt);
    }
  });

  test('AC-5: a 7- and a 40-character commit are both kept', () {
    final full = 'c42f7e4' * 5 + 'c42f7';

    expect(_parse(commit: 'c42f7e4').commit, 'c42f7e4');
    expect(_parse(commit: full).commit, full);
  });

  test('AC-5: surrounding whitespace is rejected, not trimmed', () {
    final info = _parse(
      buildName: ' 0.0.1 ',
      buildNumber: ' 1\n',
      commit: ' c42f7e4\n',
      builtAt: ' 2026-12-27T08:00:00Z',
    );

    expect(info, BuildInfo.unknown);
  });

  test('a leap day is a real moment', () {
    expect(
      _parse(builtAt: '2028-02-29T23:59:59Z').builtAt,
      DateTime.utc(2028, 2, 29, 23, 59, 59),
    );
  });
}
