import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';
import 'package:scaredy_cat/ui/components/collapsible_section.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_scare_list.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/three_scare_movie.dart';
import '../expand_scare_list.dart';
import '../spoiler_free_harness.dart';

const _modes = {'spoiler-free on': true, 'spoiler-free off': false};

void _expectNoCount() {
  for (final count in ['3', '3 scares', '3 jump scares']) {
    expect(find.textContaining(count), findsNothing, reason: count);
  }
}

void main() {
  for (final MapEntry(key: mode, value: isSpoilerFree) in _modes.entries) {
    Future<void> open(WidgetTester tester) => openWithSpoilerFree(
      tester,
      threeScareMovie,
      isSpoilerFree: isSpoilerFree,
    );

    testWidgets('AC-15, AC-21: $mode, prep starts collapsed with no count', (
      tester,
    ) async {
      await open(tester);

      expect(scareListHeader, findsOneWidget);
      for (final text in [
        ...threeScareTimestamps,
        ...threeScareDescriptions,
        'Major',
        'Minor',
      ]) {
        expect(find.text(text), findsNothing, reason: text);
      }
      expect(find.byType(ScareSummary), findsNothing);
      _expectNoCount();
    });

    testWidgets('AC-16: $mode, the header expands and collapses the list', (
      tester,
    ) async {
      await open(tester);

      await expandScareList(tester);
      for (final time in threeScareTimestamps) {
        expect(find.text(time), findsOneWidget);
      }
      expect(find.text('Minor'), findsOneWidget);
      expect(find.text('Major'), findsNWidgets(2));
      for (final description in threeScareDescriptions) {
        expect(find.text(description), findsNothing);
      }

      await tester.tap(scareListHeader);
      await tester.pumpAndSettle();
      expect(find.byType(JumpScareTile), findsNothing);
    });

    testWidgets('AC-17: $mode, a tapped row shows only its description', (
      tester,
    ) async {
      await open(tester);
      await expandScareList(tester);

      await tester.tap(find.text(threeScareTimestamps[1]));
      await tester.pumpAndSettle();

      expect(find.text('Ghost in mirror'), findsOneWidget);
      expect(find.text('Door slams'), findsNothing);
      expect(find.text('Basement twist'), findsNothing);
    });
  }

  testWidgets('AC-18: the header is a button whose expanded state follows', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openWithSpoilerFree(tester, threeScareMovie, isSpoilerFree: true);
    final header = find.bySemanticsLabel(MovieScareList.heading);

    expect(
      tester.getSemantics(header),
      isSemantics(
        label: 'Jump scares',
        isButton: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );
    await expandScareList(tester);
    expect(
      tester.getSemantics(header),
      isSemantics(
        label: 'Jump scares',
        isButton: true,
        isExpanded: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('AC-19: zero scares expands to "No jump scares listed"', (
    tester,
  ) async {
    await openWithSpoilerFree(
      tester,
      movieWithScaresAt('Quiet Film', const []),
      isSpoilerFree: true,
    );

    await expandScareList(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(MovieScareList.emptyText), findsOneWidget);
  });

  testWidgets('AC-20: with reduce-motion the list shows after one pump', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openWithSpoilerFree(tester, threeScareMovie, isSpoilerFree: true);

    await tester.tap(scareListHeader);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(JumpScareTile), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byType(CollapsibleSection),
        matching: find.byType(AnimatedSize),
      ),
      findsNothing,
    );
  });

  test('AC-21: both presets hide every count in prep', () {
    for (final isSpoilerFree in _modes.values) {
      final policy = ScareVisibilityPolicy.preset(isSpoilerFree: isSpoilerFree);
      expect(policy.prep.count, isFalse);
    }
  });
}
