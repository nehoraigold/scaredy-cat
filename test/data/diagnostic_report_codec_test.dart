import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/diagnostic_report_codec.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import '../fakes/report_builder.dart';

const _codec = DiagnosticReportCodec();

final _full = buildReport(
  kind: DiagnosticKind.warningFailure,
  name: 'PlatformException',
  library: 'haptics',
  action: 'vibrating',
  frames: ['main (package:scaredy_cat/main.dart:1:2)'],
  build: BuildInfo(
    versionName: '0.0.1',
    buildNumber: 1,
    commit: 'abc1234',
    builtAt: DateTime.utc(2027),
  ),
);

Object? _encoded(DiagnosticReport report) =>
    jsonDecode(_codec.encode([report]));

Map<String, Object> _minimal() => {
  'kind': 'error',
  'name': 'StateError',
  'frames': <Object>[],
  'platform': 'android',
};

void main() {
  test('#543 AC-15: a full report has exactly the planned keys, and no build '
      'time', () {
    expect(_encoded(_full), {
      'reports': [
        {
          'kind': 'warningFailure',
          'name': 'PlatformException',
          'library': 'haptics',
          'action': 'vibrating',
          'frames': ['main (package:scaredy_cat/main.dart:1:2)'],
          'platform': 'android',
          'version': '0.0.1',
          'build': 1,
          'commit': 'abc1234',
        },
      ],
    });
  });

  test('#543 AC-15: absent values are left out', () {
    expect(_encoded(buildReport()), {
      'reports': [_minimal()],
    });
  });

  test('a report is the same failure from the same build once decoded', () {
    final decoded = _codec.decode(_codec.encode([_full])).single;

    expect(decoded.signature, _full.signature);
    expect(_encoded(decoded), _encoded(_full));
  });

  for (final (name, broken) in <(String, Object)>[
    ('an unknown kind', _minimal()..['kind'] = 'usage'),
    ('no name', _minimal()..remove('name')),
    ('frames that are no list', _minimal()..['frames'] = 'main'),
    ('no object', 3),
  ]) {
    test('#543 AC-32: a saved report with $name is dropped alone', () {
      final text = jsonEncode({
        'reports': [broken, _minimal()],
      });

      expect(namesOf(_codec.decode(text)), ['StateError']);
    });
  }

  test('#543 AC-32: an optional value of the wrong type is left out', () {
    final text = jsonEncode({
      'reports': [_minimal()..['build'] = 'one'],
    });

    expect(_codec.decode(text).single.build.buildNumber, isNull);
  });
}
