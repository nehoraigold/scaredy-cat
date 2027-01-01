import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/reported_stack.dart';
import 'package:scaredy_cat/data/platform_errors/platform_failure_details.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

List<String> _framesOf(String stack) =>
    ReportedStack.framesOf(StackTrace.fromString(stack));

void main() {
  for (final (line, frame) in [
    ('#0      main (file:///Users/jane/app/x.dart:4:5)', 'main (x.dart:4:5)'),
    ('#1      main (file:///Users/Jane Doe/app/x.dart:4)', 'main (x.dart:4)'),
    (r'#0      main (C:\Users\jane\x.dart:4:5)', 'main (x.dart:4:5)'),
    (
      '#1      HapticFeedback.vibrate (package:flutter/src/services/'
          'haptic_feedback.dart:33:5)',
      'HapticFeedback.vibrate (package:flutter/src/services/'
          'haptic_feedback.dart:33:5)',
    ),
    (
      '#2      _rootRun (dart:async/zone.dart:1399:13)',
      '_rootRun (dart:async/zone.dart:1399:13)',
    ),
    (
      '#2      _rootRun (dart:async/zone.dart)',
      '_rootRun (dart:async/zone.dart)',
    ),
    (
      '#3      new Movie (package:scaredy_cat/movie.dart:1:2)',
      'Movie (package:scaredy_cat/movie.dart:1:2)',
    ),
  ]) {
    test('#543 AC-12: "$line" is sent as "$frame"', () {
      expect(_framesOf(line), [frame]);
    });
  }

  test('#543 AC-13: only the first 20 frames are kept', () {
    final frames = _framesOf(
      [
        for (var i = 0; i < 30; i++)
          '#$i      step$i (package:scaredy_cat/main.dart:$i:1)',
      ].join('\n'),
    );

    expect(frames, hasLength(20));
    expect(frames.first, startsWith('step0 '));
    expect(frames.last, startsWith('step19 '));
  });

  test('#543 AC-13: a frame, a library and an action are cut to 200 '
      'characters', () {
    final long = 'a' * 300;

    final report =
        const ErrorReportBuilder(
          platform: 'ios',
          build: BuildInfo.unknown,
        ).reported(
          PlatformFailureDetails(
            exception: StateError(''),
            stack: StackTrace.fromString(
              '#0      $long (package:scaredy_cat/main.dart:1:1)',
            ),
            library: long,
            action: long,
            isWarningFailure: false,
          ),
        );

    expect(report.frames.single, 'a' * 200);
    expect(report.library, 'a' * 200);
    expect(report.action, 'a' * 200);
  });

  for (final (name, stack) in [
    ('no stack', null),
    ('an empty stack', ''),
    ('free text', 'Error: The Haunting\nThe Haunting\n  at 00:42:17'),
    (
      'an asynchronous gap',
      '===== asynchronous gap ===========================',
    ),
    ('a suspension', '<asynchronous suspension>'),
    ('a cut stack', '...'),
    ('a broken line', '#0 garbage'),
    ('a frame with no file', 'dart-sdk/lib/_internal/a.dart 10:20   foo'),
    ('a web stack', '    at Object.foo (http://localhost/main.dart.js:10:20)'),
  ]) {
    test('#543 AC-14: an error with $name is still reported, with no raw '
        'line', () {
      final report =
          const ErrorReportBuilder(
            platform: 'web',
            build: BuildInfo.unknown,
          ).reported(
            FlutterErrorDetails(
              exception: StateError(''),
              stack: stack == null ? null : StackTrace.fromString(stack),
            ),
          );

      expect(report.name, 'StateError');
      expect(report.frames, isEmpty);
    });
  }

  test('#543 AC-14: a line that is no frame leaves the others', () {
    expect(
      _framesOf(
        '#0      first (package:scaredy_cat/main.dart:1:1)\n'
        '<asynchronous suspension>\n'
        '#0 garbage\n'
        '#1      second (package:scaredy_cat/main.dart:2:2)\n',
      ),
      [
        'first (package:scaredy_cat/main.dart:1:1)',
        'second (package:scaredy_cat/main.dart:2:2)',
      ],
    );
  });
}
