import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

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
/// Ready screen is on top. [isUnavailable] sets the fake device first, and
/// [backgroundAccess] what the background warning check reports.
Future<AppHarness> openReady(
  WidgetTester tester, {
  bool isUnavailable = false,
  Movie? movie,
  BackgroundWarningAccess backgroundAccess =
      BackgroundWarningAccess.unsupported,
}) async {
  final shown = movie ?? readyMovie;
  final app = AppHarness([shown]);
  app.hapticDevice.isUnavailable = isUnavailable;
  app.backgroundWarningPermission.access = backgroundAccess;
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  await openReadyScreen(tester);
  return app;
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

final testButton = find.text(ReadyScreen.testLabel);

/// The button around Test vibration's label.
final testOutlinedButton = find.ancestor(
  of: testButton,
  matching: find.bySubtype<OutlinedButton>(),
);
final startButton = find.text(ReadyScreen.startLabel);

PlaybackController playbackOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// Expects the status card to show [message]'s words and glyph.
void expectCardShows(StatusMessage message) {
  final card = find.byType(HapticStatusCard);
  expect(
    find.descendant(of: card, matching: find.text(message.text)),
    findsOneWidget,
  );
  expect(
    find.descendant(of: card, matching: findGlyph(message.glyph)),
    findsOneWidget,
  );
}
