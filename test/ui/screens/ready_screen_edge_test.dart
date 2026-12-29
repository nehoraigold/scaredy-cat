import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/haptic_check_controller.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../find_back_button.dart';
import '../large_text_phone.dart';
import 'ready_screen_harness.dart';

final _longTitle = buildMovie(
  title: 'The Haunting of the Very Long Title at Hill House Manor',
  jumpScares: [scareAt(const Duration(minutes: 1))],
);

bool _isTestEnabled(WidgetTester tester) =>
    tester.widget<OutlinedButton>(testOutlinedButton).enabled;

void main() {
  testWidgets('AC-2: a long title wraps, untruncated, at 200% text', (
    tester,
  ) async {
    await openReady(tester, movie: _longTitle);
    useLargeTextOnPhone(tester);
    await tester.pumpAndSettle();

    final title = find.descendant(
      of: find.byType(ReadyScreen),
      matching: find.text(_longTitle.title),
    );
    final paragraph = tester.renderObject<RenderParagraph>(title);
    expect(tester.takeException(), isNull);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.getSize(title).height, greaterThan(48));
  });

  testWidgets('AC-11: every target is at least 48 by 48', (tester) async {
    await openReady(tester);
    await tapAndSettle(tester, testButton);

    final targets = [
      screenBackButton,
      find.bySubtype<OutlinedButton>(),
      find.bySubtype<FilledButton>(),
    ].expand((finder) => finder.evaluate());
    expect(targets.length, 5);
    for (final element in targets) {
      final size = element.size!;
      expect(size.width, greaterThanOrEqualTo(48), reason: '${element.widget}');
      expect(
        size.height,
        greaterThanOrEqualTo(48),
        reason: '${element.widget}',
      );
    }
  });

  testWidgets('AC-11: at 200% text Start stays pinned at the bottom', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    await openReady(tester);

    expect(tester.takeException(), isNull);
    final screenBottom = tester.view.physicalSize.height;
    final startBottom = tester.getBottomLeft(find.bySubtype<FilledButton>()).dy;
    expect(startBottom, closeTo(screenBottom - AppSpacing.floatingBarGap, 1));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('#254 E-3: at 360×640 and 200% text, Test vibration scrolls '
      'fully above Start', (tester) async {
    useLargeTextOnPhone(tester);
    final app = await openReady(tester);
    await tapAndSettle(tester, testButton);
    expect(app.hapticDevice.vibrations, 1);
    expect(_isTestEnabled(tester), isFalse);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expectCardShows(HapticStatusMessage.sent);
    final testBottom = tester.getBottomLeft(testOutlinedButton).dy;
    final startTop = tester.getTopLeft(find.bySubtype<FilledButton>()).dy;
    expect(testBottom, lessThanOrEqualTo(startTop));
  });

  testWidgets('E-1: Test vibration is disabled for the cooldown', (
    tester,
  ) async {
    final app = await openReady(tester);

    await tapAndSettle(tester, testButton);
    await tapAndSettle(tester, testButton);
    expect(app.hapticDevice.vibrations, 1);
    expect(_isTestEnabled(tester), isFalse);

    await tester.pump(HapticCheckController.testCooldown);
    expect(_isTestEnabled(tester), isTrue);
  });

  testWidgets('E-2: when unavailable, Start still starts the timer', (
    tester,
  ) async {
    final app = await openReady(tester, isUnavailable: true);

    await tapAndSettle(tester, startButton);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('E-3: Start tapped twice pops only the Ready screen', (
    tester,
  ) async {
    final app = await openReady(tester);

    await tester.tap(startButton);
    await tester.tap(startButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('E-4: Start and Back in one frame pop only once', (tester) async {
    await openReady(tester);

    await tester.tap(startButton);
    await tester.tap(screenBackButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
  });

  testWidgets('#254 E-4: Back tapped twice in one frame pops only once', (
    tester,
  ) async {
    await openReady(tester);

    await tester.tap(screenBackButton);
    await tester.tap(screenBackButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ReadyScreen), findsNothing);
    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
  });

  testWidgets('E-5: a new visit starts the check again', (tester) async {
    await openReady(tester);
    await tapAndSettle(tester, testButton);
    await tapAndSettle(tester, find.text(HapticStatusCard.notFeltLabel));

    await tapAndSettle(tester, screenBackButton);
    await tapAndSettle(tester, find.text(MovieScreen.watchLabel));

    expectCardShows(HapticStatusMessage.notTested);
    expect(_isTestEnabled(tester), isTrue);
  });
}
