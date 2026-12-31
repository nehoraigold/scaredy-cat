import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';

import '../scare_row_probe.dart';
import 'component_harness.dart';

// The test font's glyphs are as wide as the font size, so "Unknown" and
// "1:23:20" need 360 dp for one line, and 234 dp when the time wraps.
const _wide = 480.0;
const _narrow = 300.0;

const _time = '1:23:20';
const _timeValue = Duration(hours: 1, minutes: 23, seconds: 20);
const _description = 'Something moves';

const _labels = {
  JumpScareType.major: 'Major',
  JumpScareType.minor: 'Minor',
  JumpScareType.unknown: 'Unknown',
};

JumpScare _scare(JumpScareType type, {String description = _description}) =>
    JumpScare(time: _timeValue, description: description, type: type);

Future<void> _pumpRows(
  WidgetTester tester,
  List<JumpScare> scares, {
  double width = _wide,
  bool showsTime = true,
}) => pumpComponent(
  tester,
  Column(
    children: [
      for (final scare in scares) JumpScareTile(scare, showsTime: showsTime),
    ],
  ),
  surface: Size(width, 640),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: type, value: label) in _labels.entries) {
    testWidgets('#498 AC-2: $label sits and looks the same with and without '
        'its time', (tester) async {
      final row = ScareRowProbe(tester, label);
      await _pumpRows(tester, [_scare(type)]);
      expect(row.rectOf(_time).left, greaterThan(row.typeRect.right));
      final offset = row.typeRect.topLeft - row.tileRect.topLeft;
      final style = row.styleOf(label);
      final height = row.tileRect.height;

      await _pumpRows(tester, [_scare(type)], showsTime: false);

      expect(row.text(_time), findsNothing);
      expect(row.typeRect.topLeft - row.tileRect.topLeft, offset);
      expect(row.styleOf(label), style);
      expect(row.tileRect.height, height);
      expect(style.fontSize, 18);
      expect(style.fontWeight, FontWeight.w600);
      expect(style.height, 21 / 18);
      expect(style.letterSpacing, 0);
      expect(style.color, appTheme(tester, row.tile).colorScheme.onSurface);
    });
  }

  testWidgets('#498 AC-3: the time is in the secondary style, with tabular '
      'figures, and never wraps', (tester) async {
    await _pumpRows(tester, [_scare(JumpScareType.minor)]);

    final row = ScareRowProbe(tester, 'Minor');
    final style = row.styleOf(_time);
    expect(style.fontSize, 16);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 19 / 16);
    expect(style.letterSpacing, 0);
    expect(style.fontFeatures, const [FontFeature.tabularFigures()]);
    expect(
      style.color,
      appTheme(tester, row.tile).colorScheme.onSurfaceVariant,
    );
    expect(tester.widget<Text>(row.text(_time)).softWrap, isFalse);
  });

  testWidgets('#498 AC-7: the time is beside the type when both fit, and '
      'under it when they don\'t', (tester) async {
    final semantics = tester.ensureSemantics();
    final row = ScareRowProbe(tester, 'Unknown');
    await _pumpRows(tester, [_scare(JumpScareType.unknown)]);
    final oneLineHeight = row.tileRect.height;
    expect(row.rectOf(_time).left, greaterThan(row.typeRect.right));
    expect(row.rectOf(_time).center.dy, row.typeRect.center.dy);
    expect(find.bySemanticsLabel('Unknown, $_time'), findsOneWidget);

    await _pumpRows(tester, [_scare(JumpScareType.unknown)], width: _narrow);

    expect(row.rectOf(_time).top, greaterThanOrEqualTo(row.typeRect.bottom));
    expect(row.rectOf(_time).left, row.typeRect.left);
    expect(row.tileRect.height, greaterThanOrEqualTo(oneLineHeight));
    expect(find.bySemanticsLabel('Unknown, $_time'), findsOneWidget);
    semantics.dispose();
  });

  for (final (name, width) in [('beside', _wide), ('under', _narrow)]) {
    testWidgets('#498 AC-9: with the time $name the type, the description '
        'opens below both, in line with the type', (tester) async {
      await _pumpRows(tester, [_scare(JumpScareType.unknown)], width: width);
      final row = ScareRowProbe(tester, 'Unknown');

      await _tap(tester, row.tile);
      final description = tester.getRect(find.text(_description));
      expect(description.top, greaterThanOrEqualTo(row.typeRect.bottom));
      expect(description.top, greaterThanOrEqualTo(row.rectOf(_time).bottom));
      expect(description.left, row.typeRect.left);
      expect(description.left - row.tileRect.left, 56);

      await _tap(tester, row.typeText);
      expect(find.text(_description), findsNothing);
    });
  }

  testWidgets('#498 E-2: an unknown scare with no description reads glyph, '
      'type, time, chevron, and expands', (tester) async {
    await _pumpRows(tester, [_scare(JumpScareType.unknown, description: '')]);
    final row = ScareRowProbe(tester, 'Unknown');

    expect(row.glyphRect.right, lessThan(row.typeRect.left));
    expect(row.typeRect.right, lessThan(row.rectOf(_time).left));
    expect(row.rectOf(_time).right, lessThan(row.chevronRect.left));

    final collapsed = row.tileRect.height;
    await _tap(tester, row.tile);
    expect(tester.takeException(), isNull);
    expect(row.tileRect.height, greaterThan(collapsed));
  });

  testWidgets('#498 E-3: the type and the time each toggle only their own '
      'row, and five quick taps leave it open', (tester) async {
    await _pumpRows(tester, [
      _scare(JumpScareType.major, description: 'Ghost in mirror'),
      _scare(JumpScareType.minor),
    ]);
    final row = ScareRowProbe(tester, 'Major');
    final time = row.text(_time);

    for (final part in [row.typeText, time]) {
      await _tap(tester, part);
      expect(find.text('Ghost in mirror'), findsOneWidget);
      await _tap(tester, part);
      expect(find.text('Ghost in mirror'), findsNothing);
    }
    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(time);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('Ghost in mirror'), findsOneWidget);
    expect(find.text(_description), findsNothing);
  });
}
