import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/scare_visibilities.dart';
import '../material_app_harness.dart';

const _doorSlam = JumpScare(
  time: Duration(seconds: 65),
  description: 'Door slams',
  type: JumpScareType.major,
);
const _mirror = JumpScare(
  time: Duration(seconds: 90),
  description: 'Face in the mirror',
  type: JumpScareType.minor,
);
const _silent = JumpScare(
  time: Duration(seconds: 120),
  description: '',
  type: JumpScareType.unknown,
);

final _doorSlamTime = formatDuration(_doorSlam.time);

Future<void> _pumpTiles(WidgetTester tester, List<JumpScare> scares) =>
    pumpInMaterialApp(
      tester,
      Column(
        children: [
          for (final scare in scares)
            JumpScareTile(scare, visibility: revealEverything),
        ],
      ),
    );

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void _expectHidden(String description) {
  expect(find.text(description), findsNothing);
  expect(find.bySemanticsLabel(description), findsNothing);
}

void _expectChevron({required bool isExpanded}) {
  final up = find.byIcon(JumpScareTile.expandedIcon);
  final down = find.byIcon(JumpScareTile.collapsedIcon);
  expect(up, isExpanded ? findsOneWidget : findsNothing);
  expect(down, isExpanded ? findsNothing : findsOneWidget);
}

void main() {
  testWidgets('#104 AC-16: time and type are separate texts with an icon', (
    tester,
  ) async {
    await _pumpTiles(tester, [_doorSlam, _mirror, _silent]);

    expect(find.text('0:01:05'), findsOneWidget);
    expect(find.text('Major'), findsOneWidget);
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
    expect(find.text('Minor'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);
  });

  testWidgets('#104 AC-17 and AC-2: a fresh tile hides its description', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpTiles(tester, [_doorSlam]);

    _expectHidden(_doorSlam.description);
    _expectChevron(isExpanded: false);
    semantics.dispose();
  });

  testWidgets('#104 AC-18 and AC-3 to AC-5: tapping toggles the description', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpTiles(tester, [_doorSlam]);

    await _tap(tester, _doorSlamTime);
    expect(find.text(_doorSlam.description), findsOneWidget);
    _expectChevron(isExpanded: true);

    await _tap(tester, _doorSlamTime);
    _expectHidden(_doorSlam.description);
    _expectChevron(isExpanded: false);
    semantics.dispose();
  });

  testWidgets(
    '#104 AC-19 and AC-6: expanding one tile keeps the other hidden',
    (tester) async {
      await _pumpTiles(tester, [_doorSlam, _mirror]);

      await _tap(tester, _doorSlamTime);

      expect(find.text(_doorSlam.description), findsOneWidget);
      expect(find.text(_mirror.description), findsNothing);
      expect(find.text(formatDuration(_mirror.time)), findsOneWidget);
    },
  );

  testWidgets('#104 AC-20: the type is announced once, not by the icon', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpTiles(tester, [_doorSlam]);

    final icon = find.byIcon(Icons.bolt_rounded);
    expect(
      find.ancestor(of: icon, matching: find.byType(ExcludeSemantics)),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('Major')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('#104 AC-21: an unknown scare with no description expands', (
    tester,
  ) async {
    await _pumpTiles(tester, [_silent]);

    await _tap(tester, 'Unknown');

    expect(tester.takeException(), isNull);
    _expectChevron(isExpanded: true);
  });

  testWidgets('E-2: a scare at zero shows the zero time', (tester) async {
    await _pumpTiles(tester, [scareAt(Duration.zero)]);

    expect(find.text('0:00:00'), findsOneWidget);
  });

  testWidgets('E-4: five quick taps leave the tile expanded', (tester) async {
    await _pumpTiles(tester, [_doorSlam]);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text(_doorSlamTime));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(_doorSlam.description), findsOneWidget);
  });

  testWidgets('AC-9: JumpScareTile', (tester) async {
    await expectRendersCleanly(
      tester,
      JumpScareTile(testMovie.jumpScares.first, visibility: revealEverything),
      find.text('0:00:05'),
    );
  });
}
