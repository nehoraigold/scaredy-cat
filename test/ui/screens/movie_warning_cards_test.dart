import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart' show storeSpoilerFree;
import '../watch_movie.dart';
import 'movie_page_harness.dart';
import 'movie_summary_harness.dart' show bottomOf, summaryCard, topOf;
import 'movie_warning_cards_harness.dart';

const _notAsked = BackgroundWarningAccess.notRequested;
const _allowed = BackgroundWarningAccess.allowed;
const _denied = BackgroundWarningAccess.denied;

final _second = movieWithScaresAt('Second', [seconds(5)]);

void main() {
  testWidgets('#524 AC-22: on a new install the card that turns warnings on '
      'sits between the Watch Movie hint and Summary', (tester) async {
    final app = await openWarnedMovie(
      tester,
      app: AppHarness([
        warnedMovie,
      ], preferenceStore: InMemoryPreferenceStore()),
      backgroundAccess: _notAsked,
    );

    expect(notAskedText, findsOneWidget);
    expect(turnOnButton, findsOneWidget);
    expect(
      topOf(tester, permissionCard),
      greaterThan(bottomOf(tester, find.text(MovieScreen.watchHint))),
    );
    expect(
      bottomOf(tester, permissionCard),
      lessThan(topOf(tester, summaryCard)),
    );
    expect(app.backgroundWarningPermission.requests, 0);
  });

  for (final (result, replacement) in [
    (_allowed, offerCard),
    (_denied, deniedText),
  ]) {
    testWidgets('#524 AC-23: two quick taps ask once, and ${result.name} '
        'replaces the card', (tester) async {
      final app = await openWarnedMovie(tester, backgroundAccess: _notAsked);
      // Pending, because the viewer can't answer the prompt between the taps.
      app.backgroundWarningPermission
        ..accessAfterRequest = result
        ..isPending = true;
      await tester.ensureVisible(turnOnButton);
      await tester.pumpAndSettle();

      await tester.tap(turnOnButton);
      await tester.tap(turnOnButton, warnIfMissed: false);
      await tester.pump();
      app.backgroundWarningPermission.answer();
      await tester.pumpAndSettle();

      expect(app.backgroundWarningPermission.requests, 1);
      expect(replacement, findsOneWidget);
      expect(warningCards, findsOneWidget);
      expect(turnOnButton, findsNothing);
    });
  }

  testWidgets('#524 AC-24: a denial shows on every movie page, with no button '
      'or popup', (tester) async {
    final app = AppHarness([warnedMovie, _second]);
    await openWarnedMovie(tester, app: app, backgroundAccess: _denied);

    for (final next in [_second.title, null]) {
      expect(deniedText, findsOneWidget);
      expect(
        find.descendant(
          of: permissionCard,
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
        findsNothing,
      );
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      if (next == null) break;
      await app.systemBack(tester);
      await app.openMovie(tester, next);
    }
  });

  testWidgets('#524 AC-25: once allowed and Not now is tapped, no card shows', (
    tester,
  ) async {
    await openWarnedMovie(tester, backgroundAccess: _allowed);
    await tapAndSettle(tester, notNowButton);

    expect(warningCards, findsNothing);
    expect(find.textContaining('Background warnings are on'), findsNothing);
  });

  for (final isUnavailable in [false, true]) {
    testWidgets('#524 AC-27: on web and desktop only the vibration card can '
        'show (unavailable: $isUnavailable)', (tester) async {
      await openWarnedMovie(
        tester,
        isUnavailable: isUnavailable,
        destination: WarningDestination.none,
      );

      expect(permissionCard, findsNothing);
      expect(offerCard, findsNothing);
      expect(vibrationCard, isUnavailable ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('#524 AC-28: while the check runs no card and no spinner shows, '
      'and a denial flashes no offer', (tester) async {
    final app = AppHarness([warnedMovie]);
    app.backgroundWarningPermission.isPending = true;
    await openWarnedMovie(tester, app: app, backgroundAccess: _denied);
    expect(warningCards, findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    app.backgroundWarningPermission.answer();
    do {
      await tester.pump(const Duration(milliseconds: 16));
      expect(offerCard, findsNothing);
    } while (tester.hasRunningAnimations);
    expect(deniedText, findsOneWidget);
  });

  testWidgets('#524 AC-31: each visit reads the permission again', (
    tester,
  ) async {
    final app = await openWarnedMovie(tester, backgroundAccess: _denied);
    expect(deniedText, findsOneWidget);

    app.backgroundWarningPermission.access = _allowed;
    await app.systemBack(tester);
    await app.openMovie(tester, warnedMovie.title);

    expect(app.backgroundWarningPermission.checks, 2);
    expect(permissionCard, findsNothing);
    expect(offerCard, findsOneWidget);
  });

  testWidgets('#524 AC-32: a movie with no scares shows no card and never '
      'checks the permission', (tester) async {
    final app = await openWarnedMovie(
      tester,
      movie: buildMovie(title: 'Calm'),
      isUnavailable: true,
      backgroundAccess: _notAsked,
    );

    // The page's own "No jump scares" card is a StatusCard too.
    expect(find.byType(NoJumpScaresCard), findsOneWidget);
    for (final card in [vibrationCard, permissionCard, offerCard]) {
      expect(card, findsNothing);
    }
    expect(app.backgroundWarningPermission.checks, 0);
  });

  testWidgets('#524 AC-33: the cards are the same with Spoiler-free on and '
      'off', (tester) async {
    final shown = <bool, List<List<String?>>>{};
    for (final spoilerFree in [true, false]) {
      final app = AppHarness([warnedMovie]);
      await storeSpoilerFree(app, value: spoilerFree);
      await openWarnedMovie(
        tester,
        app: app,
        isUnavailable: true,
        backgroundAccess: _notAsked,
      );
      shown[spoilerFree] = [
        for (final card in [vibrationCard, permissionCard])
          textsIn(tester, card),
      ];
      await app.unmount(tester);
    }

    expect(shown[true], everyElement(isNotEmpty));
    expect(shown[true], shown[false]);
  });

  for (final access in BackgroundWarningAccess.values) {
    for (final isUnavailable in [false, true]) {
      testWidgets('#524 AC-5: Watch Movie starts a timer with no card when '
          '${access.name} (vibration unavailable: $isUnavailable)', (
        tester,
      ) async {
        final app = await openWarnedMovie(
          tester,
          backgroundAccess: access,
          isUnavailable: isUnavailable,
        );

        await watchMovie(tester);

        expect(playbackOf(tester).isPlaying, isTrue);
        expect(warningCards, findsNothing);
        expect(app.backgroundWarningPermission.requests, 0);
      });
    }
  }
}
