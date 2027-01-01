import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/warning_test_offer_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_warning_cards.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../app_harness.dart';
import '../find_glyph.dart';
import 'full_movie_harness.dart' show cutNote;
import 'movie_summary_harness.dart' show summaryCard;
import 'movie_warning_cards_harness.dart';

const _inCard = SecondaryActionSize.inCard;

double _gapBelow(WidgetTester tester, Finder above, Finder below) =>
    tester.getTopLeft(below).dy - tester.getBottomLeft(above).dy;

Finder _buttonOf(Finder label) =>
    find.ancestor(of: label, matching: find.byType(SecondaryActionButton));

/// Expects one card to show [message]'s words and glyph.
void _expectCardShows(StatusMessage message) {
  final card = find.ancestor(
    of: find.text(message.text),
    matching: warningCards,
  );
  expect(card, findsOneWidget);
  expect(
    find.descendant(of: card, matching: findGlyph(message.glyph)),
    findsOneWidget,
  );
}

void main() {
  testWidgets('#524: the cards are 20 from the sides, 16 apart and 16 below '
      'the cut note, with the heading gap under them', (tester) async {
    await openWarnedMovie(
      tester,
      isUnavailable: true,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;

    expect(tester.getTopLeft(vibrationCard).dx, 20);
    expect(width - tester.getTopRight(vibrationCard).dx, 20);
    expect(_gapBelow(tester, cutNote, vibrationCard), AppSpacing.stackGap);
    expect(_gapBelow(tester, vibrationCard, offerCard), AppSpacing.stackGap);
    expect(_gapBelow(tester, offerCard, summaryCard), AppSpacing.headingTop);
  });

  testWidgets('#254 E-1: while the permission is read, no card and no gap', (
    tester,
  ) async {
    final app = AppHarness([warnedMovie]);
    app.backgroundWarningPermission.isPending = true;
    await openWarnedMovie(
      tester,
      app: app,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );

    expect(tester.getSize(find.byType(MovieWarningCards)).height, 0);
    expect(_gapBelow(tester, cutNote, summaryCard), AppSpacing.headingTop);
  });

  testWidgets('AC-6: each card has its own words and glyph', (tester) async {
    final app = await openWarnedMovie(
      tester,
      isUnavailable: true,
      backgroundAccess: BackgroundWarningAccess.notRequested,
    );

    _expectCardShows(HapticStatusMessage.unavailable);
    _expectCardShows(NotificationStatusMessage.notRequested);
    await tapAndSettle(tester, turnOnButton);
    _expectCardShows(WarningTestOfferCard.message);
    expect(app.hapticDevice.vibrations, 0);
  });

  testWidgets('#188: the offer has the vibrate glyph, an in-card Test '
      'warnings, then a 44 high Not now 4 below', (tester) async {
    await openWarnedMovie(
      tester,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );
    final test = _buttonOf(testWarningsButton);
    final notNow = find.ancestor(
      of: notNowButton,
      matching: find.bySubtype<TextButton>(),
    );
    final label = DefaultTextStyle.of(tester.element(notNowButton)).style;

    expect(WarningTestOfferCard.message.glyph, AppGlyph.vibrate);
    expect(tester.widget<SecondaryActionButton>(test).size, _inCard);
    expect(tester.getSize(test).height, 48);
    expect(_gapBelow(tester, test, notNow), 4);
    expect(tester.getSize(notNow).height, 44);
    expect(tester.getSize(notNow).width, tester.getSize(test).width);
    expect((label.fontSize, label.fontWeight), (16, FontWeight.w600));
    expect(label.color, AppColors.accent);
  });

  testWidgets('#254 E-9: Turn on is in-card, 14 below the message', (
    tester,
  ) async {
    await openWarnedMovie(
      tester,
      backgroundAccess: BackgroundWarningAccess.notRequested,
    );
    final turnOn = _buttonOf(turnOnButton);
    final message = find.ancestor(of: notAskedText, matching: find.byType(Row));

    expect(tester.widget<SecondaryActionButton>(turnOn).size, _inCard);
    expect(tester.getSize(turnOn).height, 48);
    expect(_gapBelow(tester, message.first, turnOn), 14);
  });

  testWidgets('#188 E-9: Test warnings and Not now are read as buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openWarnedMovie(
      tester,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );

    for (final label in [
      WarningTestOfferCard.testLabel,
      WarningTestOfferCard.notNowLabel,
    ]) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(label: label, isButton: true, hasTapAction: true),
        reason: label,
      );
    }
    handle.dispose();
  });
}
