import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/notification_status_message.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_size.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../app_harness.dart';
import '../find_back_button.dart';
import '../find_glyph.dart';
import '../watch_movie.dart';
import 'ready_screen_harness.dart';

final _instruction = find.text(ReadyScreen.instruction);
final _hapticCard = find.byType(HapticStatusCard);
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

  testWidgets('#254 AC-2, E-1: 20 from the sides, and 14 between the card '
      'and Test vibration with no notification card', (tester) async {
    await openReady(tester);

    expect(find.byType(NotificationStatusCard), findsNothing);
    expect(tester.getTopLeft(_hapticCard).dx, 20);
    expect(
      tester.view.physicalSize.width / tester.view.devicePixelRatio -
          tester.getTopRight(_hapticCard).dx,
      20,
    );
    expect(_gapBelow(tester, _hapticCard, testOutlinedButton), 14);
  });

  testWidgets('#254 E-1: while the permission is read, no card and no gap', (
    tester,
  ) async {
    final app = AppHarness([readyMovie]);
    app.backgroundWarningPermission
      ..access = BackgroundWarningAccess.notRequested
      ..isPending = true;
    await app.pump(tester);
    await app.openMovie(tester, readyMovie.title);
    await openReadyScreen(tester);

    expect(find.byType(NotificationStatusCard), findsNothing);
    expect(_gapBelow(tester, _hapticCard, testOutlinedButton), 14);
  });

  testWidgets('#254 AC-2: with the notification card, 14 between each', (
    tester,
  ) async {
    await openReady(tester, backgroundAccess: BackgroundWarningAccess.allowed);
    final card = find.byType(NotificationStatusCard);

    expect(_gapBelow(tester, _hapticCard, card), 14);
    expect(_gapBelow(tester, card, testOutlinedButton), 14);
  });

  testWidgets('#254 AC-7: Test vibration is standalone with the vibrate '
      'glyph', (tester) async {
    await openReady(tester);
    final button = tester.widget<SecondaryActionButton>(
      find.ancestor(
        of: testButton,
        matching: find.byType(SecondaryActionButton),
      ),
    );

    expect(button.size, SecondaryActionSize.standalone);
    expect(button.glyph, AppGlyph.vibrate);
    expect(tester.getSize(testOutlinedButton).height, 54);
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
