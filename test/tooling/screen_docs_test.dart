import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'design_docs.dart';
import 'text_expectations.dart';

const _components = 'docs/design/components.md';
const _movie = 'docs/design/screens/movie.md';
const _ready = 'docs/design/screens/ready.md';
const _timer = 'docs/design/screens/timer.md';

const _sharedWidgetRule =
    'A widget that several screens use is described in components, and a '
    "screen's file says only what differs there; the bottom bars and the fade "
    'under them are in navigation.';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('#397 AC-6: no screen file repeats a shared definition', () {
    for (final path in designDocPaths().where((path) => path != _components)) {
      expectNone(_read(path), [
        'statusCardPadding',
        'statusCardGap',
        'statusCardIcon',
        'ExpandChevron',
        'expandIcon',
        'RevealTransition',
        'sheetEdge',
        'AppElevation.sheet',
        'sheetHeading',
        'sheetTextInset',
      ]);
    }
  });

  test('#397 AC-7: the screen files name the shared widgets they use', () {
    expectAll(_read(_ready), ['`StatusCard`', '`NotificationStatusCard`']);
    expectAll(_read(_movie), ['`ExpandableCardRow`', '`ConfirmSheet`']);
    expectAll(_read(_timer), ['`ConfirmSheet`']);
    expectNone(_read(_timer), ['shell as']);
  });

  test("#397 AC-8: Ready's own rules stay in its file", () {
    expectAll(_read(_ready), [
      'HapticStatusMessage.unavailable',
      'Each Ready visit',
      'Jump scare coming up',
      'WarningTestOfferCard',
      'Vibration unavailable is a warning, with the `scareWarning` glyph',
    ]);
  });

  test("#397 AC-8: Movie's own rules stay in its file", () {
    expectAll(_read(_movie), [
      'scareRowHeight',
      'scareRowGap',
      'never spoils',
      'Stop the current movie?',
      'will start from 0:00',
      'Keep current movie',
      'Stop and watch this one',
      'no scare details',
      'opens Ready for the new movie',
    ]);
  });

  test("#397 AC-8: the timer's own rules stay in its file", () {
    expectAll(_read(_timer), [
      'End this movie?',
      'the timer will reset',
      'no scare details',
      'Keep watching',
      'End movie',
    ]);
  });

  test('#397 AC-10: DESIGN.md says where shared widgets are described', () {
    final lines = File('docs/DESIGN.md').readAsLinesSync();
    final row = lines.singleWhere((line) => line.startsWith('| [components]'));
    final lastRow = lines.lastIndexWhere(
      (line) => line.startsWith('| [about]'),
    );

    expectAll(row, ['status cards', 'expandable rows', 'confirm sheets']);
    expect(lines.indexOf(_sharedWidgetRule), greaterThan(lastRow));
  });
}
