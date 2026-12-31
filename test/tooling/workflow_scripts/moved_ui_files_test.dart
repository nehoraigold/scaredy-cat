import 'package:flutter_test/flutter_test.dart';

import 'changed_files_step.dart';

Future<void> _expectTouchesUi(
  bool expected, {
  required String from,
  required String to,
}) async {
  final result = await ChangedFilesStep.detectUiChanges.runWithMove(
    from: from,
    to: to,
  );

  expect(result.exitCode, 0, reason: result.errors);
  expect(result.outputs, {'touches_ui': '$expected'});
}

void main() {
  for (final (from, to) in [
    ('lib/ui/app_name.dart', 'lib/app_name.dart'),
    ('lib/screens/home.dart', 'lib/home.dart'),
    ('lib/components/card.dart', 'lib/card.dart'),
    ('test/ui/golden/goldens/movies_loaded.png', 'docs/movies_loaded.png'),
  ]) {
    test('detectUiChanges finds a UI change when $from moves to $to', () async {
      await _expectTouchesUi(true, from: from, to: to);
    });
  }

  test('detectUiChanges finds no UI change when a file moves between other '
      'folders', () async {
    await _expectTouchesUi(
      false,
      from: 'lib/domain/movies/movie.dart',
      to: 'lib/data/movie.dart',
    );
  });
}
