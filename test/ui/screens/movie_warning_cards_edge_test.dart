import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_cut_note.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_summary_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart' show nowPlayingBar;
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'movie_summary_harness.dart';
import 'movie_warning_cards_harness.dart';

const _notAsked = BackgroundWarningAccess.notRequested;
const _allowed = BackgroundWarningAccess.allowed;
const _denied = BackgroundWarningAccess.denied;

final _playing = movieWithScaresAt('Playing', [
  seconds(60),
], runtime: seconds(100));

/// Opens the page while the permission is still being read as [access].
Future<AppHarness> _openWhileReading(
  WidgetTester tester,
  BackgroundWarningAccess access,
) {
  final app = AppHarness([warnedMovie]);
  app.backgroundWarningPermission.isPending = true;
  return openWarnedMovie(tester, app: app, backgroundAccess: access);
}

/// Scrolls the page until [target] ends at the now-playing bar's top, or
/// leaves it where it is when it's already above.
Future<void> _scrollAboveBar(WidgetTester tester, Finder target) async {
  final page = tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(MovieScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;
  final hidden = bottomOf(tester, target) - topOf(tester, nowPlayingBar);
  if (hidden > 0) page.jumpTo(page.pixels + hidden);
  await tester.pumpAndSettle();
  expect(page.pixels, lessThanOrEqualTo(page.maxScrollExtent));
}

void main() {
  for (final (access, other) in [
    (_notAsked, permissionCard),
    (_denied, permissionCard),
    (_allowed, offerCard),
  ]) {
    testWidgets("#524 AC-26: a phone that can't vibrate shows that first, then "
        'the ${access.name} card', (tester) async {
      await openWarnedMovie(
        tester,
        isUnavailable: true,
        backgroundAccess: access,
      );

      expect(warningCards, findsNWidgets(2));
      expect(
        topOf(tester, other),
        greaterThan(bottomOf(tester, vibrationCard)),
      );
    });

    testWidgets('#524 AC-26: with vibration only the ${access.name} card '
        'shows', (tester) async {
      await openWarnedMovie(tester, backgroundAccess: access);

      expect(vibrationCard, findsNothing);
      expect(other, findsOneWidget);
    });
  }

  for (final access in [_notAsked, _denied, _allowed]) {
    testWidgets('#524 AC-29: a card that arrives late (${access.name}) moves '
        'no button and leaves Summary open', (tester) async {
      final app = await _openWhileReading(tester, access);
      await tapAndSettle(tester, summaryHeader);
      final watch = tester.getRect(watchButton);

      app.backgroundWarningPermission.answer();
      await tester.pumpAndSettle();

      expect(warningCards, findsOneWidget);
      expect(tester.getRect(watchButton), watch);
      expect(summaryText, findsOneWidget);
    });
  }

  for (final isRequest in [false, true]) {
    final pending = isRequest ? 'request' : 'check';

    Future<AppHarness> openPending(WidgetTester tester) async {
      if (!isRequest) return _openWhileReading(tester, _denied);
      final app = await openWarnedMovie(tester, backgroundAccess: _notAsked);
      app.backgroundWarningPermission.isPending = true;
      await tapAndSettle(tester, turnOnButton);
      return app;
    }

    testWidgets('#524 AC-30: a $pending that answers on the timer shows '
        'nothing there', (tester) async {
      final app = await openPending(tester);
      await tester.ensureVisible(watchButton);
      await watchMovie(tester);

      app.backgroundWarningPermission.answer();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(MovieTimerLayout), findsOneWidget);
      expect(warningCards, findsNothing);
    });

    testWidgets('#524 AC-30: a $pending that answers after leaving the page '
        'shows nothing', (tester) async {
      final app = await openPending(tester);
      await app.systemBack(tester);

      app.backgroundWarningPermission.answer();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(MoviesScreen), findsOneWidget);
      expect(warningCards, findsNothing);
    });
  }

  for (final isFinished in [false, true]) {
    for (final (access, last) in [
      (_notAsked, permissionCard),
      (_allowed, offerCard),
    ]) {
      testWidgets('#524 AC-34: with another movie '
          '${isFinished ? 'finished' : 'playing'} the ${access.name} card '
          'scrolls above the now-playing bar', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = AppHarness([_playing, warnedMovie]);
        await openWarnedMovie(
          tester,
          app: app,
          movie: _playing,
          backgroundAccess: access,
        );
        await watchMovie(tester);
        if (isFinished) await tickTo(tester, app, seconds(100));
        await app.systemBack(tester);
        await app.openMovie(tester, warnedMovie.title);
        expect(nowPlayingBar, findsOneWidget);

        await _scrollAboveBar(tester, last);

        expect(
          bottomOf(tester, last),
          lessThanOrEqualTo(topOf(tester, nowPlayingBar)),
        );
        expect(topOf(tester, last), greaterThanOrEqualTo(0));
      });
    }
  }

  testWidgets('#524 AC-40: screen readers read the page top to bottom, the '
      'cards between the cut note and Summary', (tester) async {
    final handle = tester.ensureSemantics();
    await openWarnedMovie(
      tester,
      isUnavailable: true,
      backgroundAccess: _notAsked,
    );

    final heard = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        node.label,
    ];
    final order = [
      for (final part in [
        warnedMovie.title,
        'Major',
        MovieScreen.watchLabel,
        MovieScreen.watchHint,
        '${MovieCutNote.scareTimesPrefix}${warnedMovie.cut}',
        HapticStatusMessage.unavailable.text,
        NotificationStatusMessage.notRequested.text,
        NotificationStatusMessage.turnOnLabel,
        MovieSummaryCard.heading,
        MovieScreen.jumpScaresHeading,
      ])
        heard.indexWhere((label) => label.contains(part)),
    ];
    expect(order, isNot(contains(-1)), reason: '$heard');
    expect(order, [...order]..sort(), reason: '$heard');
    handle.dispose();
  });
}
