import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/next_scare_card.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/three_scare_movie.dart';
import '../app_harness.dart';
import '../expect_no_spoilers.dart';
import '../spoiler_free_harness.dart';

Future<AppHarness> _watch(WidgetTester tester, [Movie? movie]) =>
    watchWithSpoilerFree(
      tester,
      movie ?? threeScareMovie,
      isSpoilerFree: false,
    );

Future<void> _tickTo(WidgetTester tester, AppHarness app, Duration at) async {
  app.clock.tickAt(at);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-29: off adds only the next description', (tester) async {
    await _watch(tester);

    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('Minor scare'), findsOneWidget);
    expect(find.text('Door slams'), findsOneWidget);
    expectNoSpoilers(exceptDescriptions: ['Door slams']);
  });

  testWidgets('AC-30: past 0:30 the description moves on, never early', (
    tester,
  ) async {
    final app = await _watch(tester);
    expect(find.text('Ghost in mirror'), findsNothing);

    await _tickTo(tester, app, seconds(31));

    expect(find.text('Ghost in mirror'), findsOneWidget);
    expectNoSpoilers(exceptDescriptions: ['Ghost in mirror']);
  });

  testWidgets('AC-31: imminent and no-more-warnings behave as when on', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickTo(tester, app, seconds(21));
    expect(
      find.text(PlaybackPhaseLabel.imminent.toUpperCase()),
      findsOneWidget,
    );

    await _tickTo(tester, app, seconds(125));
    expect(find.text(PlaybackPhaseLabel.noMore.toUpperCase()), findsOneWidget);
    expect(find.byType(NextScareCard), findsNothing);
  });

  testWidgets('AC-32: a long description wraps at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const longDescription =
        'The lights flicker out one by one down the long hallway, and when '
        'they come back a pale figure stands right behind her in the mirror';
    await _watch(
      tester,
      Movie(
        title: 'Long',
        jumpScares: [
          JumpScare(
            time: seconds(30),
            description: longDescription,
            type: JumpScareType.major,
          ),
        ],
      ),
    );

    await tester.ensureVisible(find.text(longDescription));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(longDescription), findsOneWidget);
  });

  testWidgets('AC-33: off, the card label includes the description', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _watch(tester);

    expect(
      find.bySemanticsLabel('Next scare: minor. Door slams'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
