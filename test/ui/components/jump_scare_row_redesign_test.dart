import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'component_harness.dart';

const _scare = JumpScare(
  time: Duration(minutes: 3, seconds: 5),
  description: 'A face in the window',
  type: JumpScareType.major,
);

JumpScare _of(JumpScareType type, {Duration time = Duration.zero}) =>
    JumpScare(time: time, description: 'Hidden', type: type);

Future<void> _pumpCard(
  WidgetTester tester,
  List<JumpScare> scares, {
  double textScale = 1,
}) => pumpComponent(
  tester,
  SizedBox(
    width: 320,
    child: DividedCard(
      children: [
        for (final scare in scares) JumpScareTile(scare, showsTime: true),
      ],
    ),
  ),
  textScale: textScale,
);

Finder _glyph(AppGlyph glyph) => find.byWidgetPredicate(
  (widget) => widget is GlyphIcon && widget.glyph == glyph,
);

void main() {
  testWidgets('AC-22: a row starts collapsed, a tap shows the description '
      'under the type, and a second tap hides it', (tester) async {
    await _pumpCard(tester, [_scare]);
    expect(find.text(_scare.description), findsNothing);
    expect(_glyph(AppGlyph.expand), findsOneWidget);

    await tester.tap(find.byType(JumpScareTile));
    await tester.pumpAndSettle();
    final description = find.text(_scare.description);
    final rowLeft = tester.getTopLeft(find.byType(JumpScareTile)).dx;
    expect(tester.getTopLeft(description).dx - rowLeft, 56);
    expect(
      tester.getTopLeft(description).dx,
      tester.getTopLeft(find.text('Major')).dx,
    );
    expect(_glyph(AppGlyph.collapse), findsOneWidget);

    await tester.tap(find.text('0:03:05'));
    await tester.pumpAndSettle();
    expect(find.text(_scare.description), findsNothing);
    expect(_glyph(AppGlyph.expand), findsOneWidget);
  });

  testWidgets('AC-22: with reduced motion the row expands at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pumpCard(tester, [_scare]);
    final collapsed = tester.getSize(find.byType(JumpScareTile)).height;

    await tester.tap(find.byType(JumpScareTile));
    await tester.pump();

    expect(find.text(_scare.description), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    expect(
      tester.getSize(find.byType(JumpScareTile)).height,
      greaterThan(collapsed),
    );
  });

  testWidgets('AC-23: each row is one button with its expanded state, the '
      'type, which shows as text too, and the time', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpCard(tester, [
      for (final type in JumpScareType.values) _of(type),
    ]);

    for (final label in ['Major', 'Minor', 'Unknown']) {
      expect(find.text(label), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('$label, 0:00:00')),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
    }

    await tester.tap(find.text('Major'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Major, 0:00:00')),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-24: times at 0 and over an hour use tabular figures and '
      'stay on one line at 2x text', (tester) async {
    await _pumpCard(tester, [
      _of(JumpScareType.minor),
      _of(JumpScareType.minor, time: const Duration(hours: 1, seconds: 7)),
    ], textScale: 2);

    for (final time in ['0:00:00', '1:00:07']) {
      final text = tester.widget<Text>(find.text(time));
      expect(
        text.style!.fontFeatures,
        AppContentTypography.scareMeta.fontFeatures,
      );
      expect(text.softWrap, isFalse);
      final lineHeight = tester.getSize(find.text(time)).height;
      expect(lineHeight, lessThan(2 * 2 * 18));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-3: scare rows are 62 dp counting the hairline above them, '
      'and AC-2: N rows have N−1 full-width lines', (tester) async {
    await _pumpCard(tester, [for (var i = 0; i < 3; i++) _scare]);
    final rows = find.byType(JumpScareTile);

    // The Movie card's heading puts a hairline above the first row too.
    expect(tester.getSize(rows.at(0)).height, 61);
    expect(tester.getSize(rows.at(1)).height, 61);
    expect(tester.getSize(find.byType(DividedCard)).height, 3 * 61 + 2);
    expect(
      tester.getBottomLeft(rows.at(2)).dy - tester.getBottomLeft(rows.at(1)).dy,
      62,
    );
    final lines = find.byWidgetPredicate(
      (widget) =>
          widget is ColoredBox &&
          widget.color == AppLook.standard.surface.hairline,
    );
    expect(lines, findsNWidgets(2));
    final card = tester.getRect(find.byType(DividedCard));
    for (var index = 0; index < 2; index++) {
      final rect = tester.getRect(lines.at(index));
      expect(rect.left, card.left);
      expect(rect.width, card.width);
    }
  });

  testWidgets('#422: without its time, a row shows and reads only the type, '
      'in the lead style', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const JumpScareTile(_scare, showsTime: false));

    expect(find.text('0:03:05'), findsNothing);
    expect(find.bySemanticsLabel('Major'), findsOneWidget);
    final type = find.text('Major');
    expect(
      tester.widget<Text>(type).style,
      AppContentTypography.scareLead.copyWith(
        color: appTheme(tester, type).colorScheme.onSurface,
      ),
    );
    semantics.dispose();
  });

  testWidgets('AC-7: the row draws its scare glyph at 24, the chevron at 20', (
    tester,
  ) async {
    await _pumpCard(tester, [_scare]);

    expect(
      tester.getSize(_glyph(AppGlyph.scareWarningMajor)),
      const Size(24, 24),
    );
    expect(tester.getSize(_glyph(AppGlyph.expand)), const Size(20, 20));
  });
}
