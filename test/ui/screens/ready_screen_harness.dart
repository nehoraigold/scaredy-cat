import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/warning_test_offer_card.dart';

import '../../fakes/movie_builder.dart';
import '../app_harness.dart';
import '../find_glyph.dart';
import '../watch_movie.dart';

final readyMovie = buildMovie(
  title: 'The Haunting',
  jumpScares: const [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'A door slams behind her',
      type: JumpScareType.major,
    ),
  ],
);

/// Opens [movie] in the full app over fakes and taps Watch Movie, so the
/// Ready screen is on top. [isUnavailable] sets the fake device first,
/// [backgroundAccess] what the background warning check reports, and
/// [destination] where background warnings arrive. Pass [app] to set up
/// anything else, such as stored preferences, before it pumps.
Future<AppHarness> openReady(
  WidgetTester tester, {
  bool isUnavailable = false,
  Movie? movie,
  BackgroundWarningAccess backgroundAccess =
      BackgroundWarningAccess.unsupported,
  WarningDestination destination = WarningDestination.phone,
  AppHarness? app,
}) async {
  final shown = movie ?? readyMovie;
  final harness = app ?? AppHarness([shown]);
  harness.hapticDevice.isUnavailable = isUnavailable;
  harness.backgroundWarningPermission.access = backgroundAccess;
  harness.warningDestination = destination;
  await harness.pump(tester);
  await harness.openMovie(tester, shown.title);
  await openReadyScreen(tester);
  return harness;
}

/// Scrolls [target] into view, taps it and settles. A tap that would miss
/// fails the test, so a test never checks a state the tap didn't reach.
Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  _failMissedTaps();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void _failMissedTaps() {
  final wasFatal = WidgetController.hitTestWarningShouldBeFatal;
  WidgetController.hitTestWarningShouldBeFatal = true;
  addTearDown(() => WidgetController.hitTestWarningShouldBeFatal = wasFatal);
}

final startButton = find.text(ReadyScreen.startLabel);
final offerCard = find.byType(WarningTestOfferCard);
final testWarningsButton = find.text(WarningTestOfferCard.testLabel);
final notNowButton = find.text(WarningTestOfferCard.notNowLabel);

PlaybackController playbackOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// Expects one status card to show [message]'s words and glyph.
void expectCardShows(StatusMessage message) {
  final card = find.ancestor(
    of: find.text(message.text),
    matching: find.byType(StatusCard),
  );
  expect(card, findsOneWidget);
  expect(
    find.descendant(of: card, matching: findGlyph(message.glyph)),
    findsOneWidget,
  );
}
