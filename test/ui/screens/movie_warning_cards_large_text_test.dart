import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/warning_test_offer_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../large_text_phone.dart';
import '../watch_movie.dart';
import 'movie_timer_harness.dart' show expectFullyOnScreen;
import 'movie_warning_cards_harness.dart';

const _notAsked = BackgroundWarningAccess.notRequested;
const _allowed = BackgroundWarningAccess.allowed;

void main() {
  for (final (access, label, minHeight) in [
    (_notAsked, NotificationStatusMessage.turnOnLabel, 48.0),
    (_allowed, WarningTestOfferCard.testLabel, 48.0),
    (_allowed, WarningTestOfferCard.notNowLabel, 44.0),
  ]) {
    testWidgets('#524 AC-41: at 360×640 and 2x text "$label" scrolls fully '
        'into view and is at least $minHeight high', (tester) async {
      useLargeTextOnPhone(tester);
      await openWarnedMovie(tester, backgroundAccess: access);
      final button = find.ancestor(
        of: find.text(label),
        matching: find.bySubtype<ButtonStyleButton>(),
      );

      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expectFullyOnScreen(tester, button);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(minHeight));
      expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
    });
  }

  testWidgets('#524 AC-41: at 2x text Watch Movie still starts the timer with '
      'a card under it', (tester) async {
    useLargeTextOnPhone(tester);
    await openWarnedMovie(tester, backgroundAccess: _notAsked);
    await tester.ensureVisible(watchButton);
    await tester.pumpAndSettle();

    await watchMovie(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
  });
}
