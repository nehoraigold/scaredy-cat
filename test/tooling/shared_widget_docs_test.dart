import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'design_docs.dart';
import 'text_expectations.dart';

const _components = 'docs/design/components.md';

List<String> _pathsDefining(String widget) => [
  for (final path in designDocPaths())
    for (final line in File(path).readAsLinesSync())
      if (line.trimLeft().startsWith('- `$widget`')) path,
];

void main() {
  test('#397 AC-1: each shared widget is defined once, in components', () {
    for (final widget in [
      'StatusCard',
      'NotificationStatusCard',
      'ExpandableCardRow',
      'ConfirmSheet',
    ]) {
      expect(_pathsDefining(widget), [_components], reason: widget);
    }
  });

  test('#397 AC-2: the StatusCard entry has all its rules', () {
    final entry = designDocEntry(_components, '`StatusCard`');

    expectAll(entry, [
      'AppCard',
      'statusCardPadding',
      'statusCardGap',
      'statusCardIcon',
      'statusMessage',
      'secondary',
      'error',
      'live region',
      'fade',
      'move',
      'reduce-motion',
      '#220',
      '#257',
    ]);
    expectNone(entry, ['Settings save error', 'both status cards']);
  });

  test('#397 AC-3: the NotificationStatusCard entry has all its rules', () {
    final entry = designDocEntry(_components, '`NotificationStatusCard`');

    expectAll(entry, [
      '#141',
      'Turn on background warnings',
      'inCard',
      'Background warnings are on.',
      'one-time notice',
      'permission is read',
      'web and desktop',
      'bell',
      'scareWarning',
    ]);
    expectNone(entry, ['Each Ready visit', 'Jump scare coming up']);
  });

  test('#397 AC-4: the ExpandableCardRow entry has all its rules', () {
    final entry = designDocEntry(_components, '`ExpandableCardRow`');

    expectAll(entry, [
      'CardRowInk',
      'closed',
      'ExpandChevron',
      'expandIcon',
      'chevron',
      'collapse',
      'half turn',
      '180°',
      'T8',
      'RevealTransition',
      'mid-way',
      'reduce-motion',
      'into view',
      'expanded state',
      '#220',
    ]);
    expectNone(entry, ['JumpScareTile', 'scareRowHeight']);
  });

  test('#397 AC-5: the ConfirmSheet entry has all its rules', () {
    final entry = designDocEntry(_components, '`ConfirmSheet`');

    expectAll(entry, [
      'scrim',
      'sheetEdge',
      'RaisedSurface',
      'AppElevation.sheet',
      'sheetTop',
      'sheetHeading',
      'sheetBody',
      'sheetTextInset',
      'PrimaryActionButton',
      'SecondaryActionButton',
      'red',
      'Dismiss',
      'swipe',
      'Back',
      'haptic',
      'T11',
      'reduce-motion',
      'large text',
    ]);
    expectNone(entry, [
      'Stop the current movie?',
      'Keep current movie',
      'End this movie?',
      'Keep watching',
    ]);
  });
}
