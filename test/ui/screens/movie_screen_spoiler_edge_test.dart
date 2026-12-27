import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/next_scare_card.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/three_scare_movie.dart';
import '../spoiler_free_harness.dart';
import '../timer_harness.dart';

final _imminentLabel = find.text(PlaybackPhaseLabel.imminent.toUpperCase());

void main() {
  testWidgets('AC-47: after a single scare passes, no more warnings', (
    tester,
  ) async {
    final app = await watchWithSpoilerFree(
      tester,
      movieWithScaresAt('One Scare', [seconds(30)]),
      isSpoilerFree: true,
    );

    await tickTo(tester, app, seconds(31));

    expect(tester.takeException(), isNull);
    expect(find.text(PlaybackPhaseLabel.noMore.toUpperCase()), findsOneWidget);
    expect(find.byType(NextScareCard), findsNothing);
  });

  testWidgets('AC-48: a scare at 0:00 starts imminent', (tester) async {
    await watchWithSpoilerFree(
      tester,
      movieWithScaresAt('Cold Open', [Duration.zero, seconds(30)]),
      isSpoilerFree: true,
    );

    expect(_imminentLabel, findsOneWidget);
    expect(find.byType(NextScareCard), findsOneWidget);
  });

  testWidgets('AC-48: two scares at the same time show one card', (
    tester,
  ) async {
    await watchWithSpoilerFree(
      tester,
      movieWithScaresAt('Twins', [seconds(30), seconds(30)]),
      isSpoilerFree: false,
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(NextScareCard), findsOneWidget);
    expect(find.text('Scare at ${seconds(30)}'), findsOneWidget);
  });

  // A scare exactly at the elapsed time is due, not upcoming
  // (JumpScareSchedule.nextAfter), so "at" the scare is pinned as the last
  // moment before it, and the moment it fires.
  testWidgets('AC-49: paused just before a scare, the card shows it as '
      'imminent with its description when off', (tester) async {
    final app = await watchWithSpoilerFree(
      tester,
      threeScareMovie,
      isSpoilerFree: false,
    );

    await tickTo(tester, app, const Duration(seconds: 29, milliseconds: 500));
    await tapPlaybackControl(tester);

    expect(find.text(PlaybackPhaseLabel.paused.toUpperCase()), findsOneWidget);
    expect(find.text('00:01'), findsOneWidget);
    expect(find.text('Door slams'), findsOneWidget);
    expect(app.alert.warned, isEmpty);
  });

  testWidgets('AC-49: at the scare time it fires and the card moves on', (
    tester,
  ) async {
    final app = await watchWithSpoilerFree(
      tester,
      threeScareMovie,
      isSpoilerFree: false,
    );

    await tickTo(tester, app, seconds(30));
    await tapPlaybackControl(tester);

    expect(app.alert.warned, [threeScareMovie.jumpScares.first]);
    expect(find.text('Door slams'), findsNothing);
    expect(find.text('Ghost in mirror'), findsOneWidget);
  });
}
