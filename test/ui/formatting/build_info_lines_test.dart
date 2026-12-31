import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/formatting/build_info/build_info_lines.dart';

final _builtAt = DateTime.utc(2026, 12, 27, 8);

void main() {
  test('AC-8: a full stamp gives the three lines', () {
    final info = BuildInfo(
      versionName: '0.0.1',
      buildNumber: 1,
      commit: 'c42f7e4',
      builtAt: _builtAt,
    );

    expect(
      BuildInfoLines.of(info),
      'Version 0.0.1 (1)\nCommit c42f7e4\nBuilt 27 Dec 2026, 08:00 UTC',
    );
  });

  test('AC-9: a full commit shows only its first 7 characters', () {
    const info = BuildInfo(commit: 'c42f7e4c42f7e4c42f7e4c42f7e4c42f7e4c42f7');

    expect(BuildInfoLines.of(info).split('\n')[1], 'Commit c42f7e4');
  });

  test('AC-10: no build number shows the version name alone', () {
    const info = BuildInfo(versionName: '0.0.1');

    expect(BuildInfoLines.of(info).split('\n').first, 'Version 0.0.1');
  });

  test('AC-10: an unknown stamp says unknown on each line', () {
    expect(
      BuildInfoLines.of(BuildInfo.unknown),
      'Version unknown\nCommit unknown\nBuild time unknown',
    );
  });

  test('AC-10: each field falls back on its own, always in three lines', () {
    final cases = {
      BuildInfo(commit: 'c42f7e4', builtAt: _builtAt):
          'Version unknown\nCommit c42f7e4\nBuilt 27 Dec 2026, 08:00 UTC',
      BuildInfo(versionName: '0.0.1', buildNumber: 1, builtAt: _builtAt):
          'Version 0.0.1 (1)\nCommit unknown\nBuilt 27 Dec 2026, 08:00 UTC',
      const BuildInfo(versionName: '0.0.1', commit: 'c42f7e4'):
          'Version 0.0.1\nCommit c42f7e4\nBuild time unknown',
    };

    for (final MapEntry(key: info, value: lines) in cases.entries) {
      expect(BuildInfoLines.of(info), lines);
      expect(BuildInfoLines.of(info).split('\n'), hasLength(3));
    }
  });

  test('#248 E-9: the version name alone is "Version X" or unknown', () {
    final cases = {
      const BuildInfo(versionName: '0.0.1', buildNumber: 1): 'Version 0.0.1',
      const BuildInfo(versionName: '0.0.1'): 'Version 0.0.1',
      const BuildInfo(buildNumber: 1): 'Version unknown',
      BuildInfo.unknown: 'Version unknown',
    };

    for (final MapEntry(key: info, value: name) in cases.entries) {
      expect(BuildInfoLines.versionName(info), name);
    }
  });

  test('#248 E-9: the build number shows only with a known version name', () {
    final cases = {
      const BuildInfo(versionName: '0.0.1', buildNumber: 1):
          'Version 0.0.1 (1)',
      const BuildInfo(versionName: '0.0.1'): 'Version 0.0.1',
      const BuildInfo(buildNumber: 1): 'Version unknown',
      BuildInfo.unknown: 'Version unknown',
    };

    for (final MapEntry(key: info, value: line) in cases.entries) {
      expect(BuildInfoLines.of(info).split('\n').first, line);
    }
  });
}
