import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/ready_checks.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../app_harness.dart';
import '../find_back_button.dart';
import '../find_glyph.dart';
import '../watch_movie.dart';
import 'ready_screen_harness.dart';

final _instruction = find.text(ReadyScreen.instruction);
final _unavailableCard = find.ancestor(
  of: find.text(HapticStatusMessage.unavailable.text),
  matching: find.byType(StatusCard),
);
const _inCard = SecondaryActionSize.inCard;
final _start = find.bySubtype<FilledButton>();

double _gapBelow(WidgetTester tester, Finder above, Finder below) =>
    tester.getTopLeft(below).dy - tester.getBottomLeft(above).dy;

void main() {
  testWidgets('#254 AC-2: ScreenHeader with a 48 back button and a 32/w700 '
      'title', (tester) async {
    await openReady(tester);
    final title = find.descendant(
      of: find.byType(ScreenHeader),
      matching: find.text(readyMovie.title),
    );
    final style = DefaultTextStyle.of(tester.element(title)).style
        .merge(tester.widget<Text>(title).style);

    expect(tester.getSize(screenBackButton), const Size.square(48));
    expect((style.fontSize, style.fontWeight), (32, FontWeight.w700));
  });

  testWidgets('#254 AC-2: the instruction is 17 dp in the instruction color, '
      'inset 16/4/20', (tester) async {
    await openReady(tester);
    final text = tester.widget<Text>(_instruction);
    final padding = tester.widget<Padding>(
      find.ancestor(of: _instruction, matching: find.byType(Padding)).first,
    );

    expect(text.style?.fontSize, 17);
    expect(text.style?.color, AppSurfaceColors.instruction);
    expect(padding.padding, const EdgeInsets.fromLTRB(4, 16, 4, 20));
  });

  testWidgets('#254 AC-2: the cards are 20 from the sides', (tester) async {
    await openReady(tester, isUnavailable: true);

    expect(tester.getTopLeft(_unavailableCard).dx, 20);
    expect(
      tester.view.physicalSize.width / tester.view.devicePixelRatio -
          tester.getTopRight(_unavailableCard).dx,
      20,
    );
  });

  testWidgets('#254 E-1: while the permission is read, no card and no gap', (
    tester,
  ) async {
    final app = AppHarness([readyMovie]);
    app.hapticDevice.isUnavailable = true;
    app.backgroundWarningPermission
      ..access = BackgroundWarningAccess.allowed
      ..isPending = true;
    await app.pump(tester);
    await app.openMovie(tester, readyMovie.title);
    await openReadyScreen(tester);

    expect(find.byType(NotificationStatusCard), findsNothing);
    expect(offerCard, findsNothing);
    expect(
      tester.getSize(find.byType(ReadyChecks)).height,
      tester.getSize(_unavailableCard).height,
    );
  });

  testWidgets('#254 AC-2, #188 AC-4: the unavailable, notification and '
      'offer cards, 14 apart', (tester) async {
    await openReady(
      tester,
      isUnavailable: true,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );
    final card = find.byType(NotificationStatusCard);

    expect(_gapBelow(tester, _unavailableCard, card), 14);
    expect(_gapBelow(tester, card, offerCard), 14);
  });

  testWidgets('#188: the offer has the vibrate glyph, an in-card Test '
      'warnings, then a 44 high Not now 4 below', (tester) async {
    await openReady(tester, backgroundAccess: BackgroundWarningAccess.allowed);
    final test = find.ancestor(
      of: testWarningsButton,
      matching: find.byType(SecondaryActionButton),
    );
    final notNow = find.ancestor(
      of: notNowButton,
      matching: find.bySubtype<TextButton>(),
    );
    final label = DefaultTextStyle.of(tester.element(notNowButton)).style;

    expect(
      find.descendant(of: offerCard, matching: findGlyph(AppGlyph.vibrate)),
      findsOneWidget,
    );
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
    await openReady(
      tester,
      backgroundAccess: BackgroundWarningAccess.notRequested,
    );
    final turnOn = find.ancestor(
      of: find.text(NotificationStatusMessage.turnOnLabel),
      matching: find.byType(SecondaryActionButton),
    );
    final message = find.ancestor(
      of: find.text(NotificationStatusMessage.notRequested.text),
      matching: find.byType(Row),
    );

    expect(
      tester.widget<SecondaryActionButton>(turnOn).size,
      SecondaryActionSize.inCard,
    );
    expect(tester.getSize(turnOn).height, 48);
    expect(_gapBelow(tester, message.first, turnOn), 14);
  });

  testWidgets('#254 AC-9: Start floats over the fade, 16 from each side, '
      '58 high, with the play glyph', (tester) async {
    await openReady(tester);
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;

    expect(
      find.descendant(of: find.byType(FloatingBottomBar), matching: _start),
      findsOneWidget,
    );
    expect(find.byType(BottomFade), findsOneWidget);
    expect(tester.getTopLeft(_start).dx, 16);
    expect(tester.getTopRight(_start).dx, width - 16);
    expect(tester.getSize(_start).height, 58);
    expect(
      find.descendant(of: _start, matching: findGlyph(AppGlyph.play)),
      findsOneWidget,
    );
  });

  testWidgets('#254 AC-9: tapping Start starts the movie', (tester) async {
    final app = await openReady(tester);

    await tapAndSettle(tester, _start);

    expect(playbackOf(tester).hasStarted, isTrue);
    expect(app.clock.isRunning, isTrue);
    expect(find.byType(ReadyScreen), findsNothing);
  });
}
