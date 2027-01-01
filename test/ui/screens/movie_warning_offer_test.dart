import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/warnings/warning_test_offer_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'movie_warning_cards_harness.dart';
import 'settings_screen_harness.dart';
import 'warning_test_harness.dart';

const _allowed = BackgroundWarningAccess.allowed;

final _playing = movieWithScaresAt('Playing', [seconds(600)]);

void main() {
  testWidgets('#188 AC-4: the offer says what the test is for', (tester) async {
    await openWarnedMovie(tester, backgroundAccess: _allowed);

    expect(
      WarningTestOfferCard.message.text,
      'Make sure you will feel warnings with your phone locked.',
    );
    expect(find.text(WarningTestOfferCard.message.text), findsOneWidget);
    expect(testWarningsButton, findsOneWidget);
    expect(notNowButton, findsOneWidget);
  });

  testWidgets('#524 AC-39: opening the test from the offer and coming back '
      'leaves the playing movie alone', (tester) async {
    final app = AppHarness([_playing, warnedMovie]);
    await openWarnedMovie(
      tester,
      app: app,
      movie: _playing,
      backgroundAccess: _allowed,
    );
    await watchMovie(tester);
    app.clock.tickAt(seconds(30));
    await app.systemBack(tester);
    await app.openMovie(tester, warnedMovie.title);

    await tapAndSettle(tester, testWarningsButton);
    expect(testScreen, findsOneWidget);
    await app.systemBack(tester);

    expect(offerCard, findsOneWidget);
    expect(playbackOf(tester).movie, same(_playing));
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(playbackOf(tester).elapsed, seconds(30));
    expect(app.warningTestSender.sends, isEmpty);
  });

  testWidgets('#188 AC-10: after Not now the test still works from Settings', (
    tester,
  ) async {
    final app = AppHarness([warnedMovie])
      ..settingsMenu = menuFor(WarningDestination.phone);
    await openWarnedMovie(tester, app: app, backgroundAccess: _allowed);
    await tapAndSettle(tester, notNowButton);
    await app.systemBack(tester);

    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, WarningsArea.title);
    await openWarningTest(tester);
    await sendTest(tester);

    expect(app.warningTestSender.sends, hasLength(1));
  });

  testWidgets('#188 E-7: a permission revoked on the test screen changes '
      'nothing until the next visit', (tester) async {
    final app = await openWarnedMovie(tester, backgroundAccess: _allowed);
    await tapAndSettle(tester, testWarningsButton);
    app.backgroundWarningPermission.access = BackgroundWarningAccess.denied;

    await app.systemBack(tester);

    expect(permissionCard, findsNothing);
    expect(offerCard, findsOneWidget);
  });
}
