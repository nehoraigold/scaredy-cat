import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/warning_test_offer_card.dart';

import '../../fakes/movie_builder.dart';
import '../app_harness.dart';

export '../navigation/now_playing_harness.dart' show playbackOf;

/// A movie that fills every part of its page, so a test sees the cards
/// between the others.
final warnedMovie = buildMovie(
  title: 'The Haunting',
  cut: 'Theatrical',
  description: 'Guests spend a night in an old house.',
  jumpScares: const [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'A door slams behind her',
      type: JumpScareType.major,
    ),
  ],
);

/// Opens [movie]'s page in the full app over fakes. [isUnavailable] sets
/// whether the phone can't vibrate, [backgroundAccess] what the background
/// warning check reports, and [destination] where background warnings arrive.
/// Pass [app] to set up anything else, such as stored preferences, before it
/// pumps.
Future<AppHarness> openWarnedMovie(
  WidgetTester tester, {
  bool isUnavailable = false,
  Movie? movie,
  BackgroundWarningAccess backgroundAccess =
      BackgroundWarningAccess.unsupported,
  WarningDestination destination = WarningDestination.phone,
  AppHarness? app,
}) async {
  final shown = movie ?? warnedMovie;
  final harness = app ?? AppHarness([shown]);
  harness.hapticDevice.isUnavailable = isUnavailable;
  harness.backgroundWarningPermission.access = backgroundAccess;
  harness.warningDestination = destination;
  await harness.pump(tester);
  await harness.openMovie(tester, shown.title);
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

final offerCard = find.byType(WarningTestOfferCard);
final testWarningsButton = find.text(WarningTestOfferCard.testLabel);
final notNowButton = find.text(WarningTestOfferCard.notNowLabel);

final permissionCard = find.byType(NotificationStatusCard);
final turnOnButton = find.text(NotificationStatusMessage.turnOnLabel);
final notAskedText = find.text(NotificationStatusMessage.notRequested.text);
final deniedText = find.text(NotificationStatusMessage.denied.text);

final vibrationCard = find.ancestor(
  of: find.text(HapticStatusMessage.unavailable.text),
  matching: find.byType(StatusCard),
);

/// Any of the warning cards.
final warningCards = find.byType(StatusCard);
