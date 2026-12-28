import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../pressed_fill_probe.dart';
import '../record_platform_messages.dart';
import '../theme/contrast_ratio.dart';
import '../theme/glass_backdrops.dart';
import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

const _playingLabel =
    'Now playing: $barTitle. Next warning in, 2 minutes 5 seconds. '
    'Opens the movie.';

final _states = <String, (PlaybackStatus, ScareCountdown?)>{
  'playing': (PlaybackStatus.playing, secondsLeft(125)),
  'imminent': (PlaybackStatus.playing, secondsLeft(9)),
  'paused': (PlaybackStatus.paused, secondsLeft(125)),
  'no more warnings': (PlaybackStatus.playing, null),
  'finished': (PlaybackStatus.finished, null),
};

final _card = find.byType(GlassSurface);

Iterable<SemanticsNode> _ancestorsOf(SemanticsNode node) sync* {
  for (var parent = node.parent; parent != null; parent = parent.parent) {
    yield parent;
  }
}

EdgeInsets _margins(WidgetTester tester) {
  final bar = tester.getRect(find.byType(NowPlayingBar));
  final card = tester.getRect(_card);
  return EdgeInsets.fromLTRB(
    card.left - bar.left,
    card.top - bar.top,
    bar.right - card.right,
    bar.bottom - card.bottom,
  );
}

void main() {
  testWidgets('AC-12, #252 AC-7: the bar is a button node with the full '
      'label, with the toggle a separate button inside it', (tester) async {
    final semantics = tester.ensureSemantics();
    var opens = 0;
    var toggles = 0;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      onTap: () => opens++,
      onToggle: () => toggles++,
    );

    final bar = tester.getSemantics(find.bySemanticsLabel(_playingLabel));
    final toggle = tester.getSemantics(find.bySemanticsLabel('Pause movie'));
    final buttonNode = isSemantics(
      isButton: true,
      hasTapAction: true,
      isLiveRegion: false,
    );
    expect(bar, buttonNode);
    expect(toggle, buttonNode);
    expect(_ancestorsOf(toggle), contains(same(bar)));
    expect(bar.label, isNot(contains('Pause movie')));
    expect(bar.label, isNot(contains('Resume movie')));
    expect(find.bySemanticsLabel(barTitle), findsNothing);
    expect(find.bySemanticsLabel('02:05'), findsNothing);

    tester.semantics.tap(find.semantics.byLabel('Pause movie'));
    tester.semantics.tap(find.semantics.byLabel(_playingLabel));
    expect((toggles, opens), (1, 1));
    semantics.dispose();
  });

  testWidgets('AC-12: paused keeps the frozen time in the label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(125));
    expect(
      find.bySemanticsLabel(
        'Now playing: $barTitle. Paused, 2 minutes 5 seconds. '
        'Opens the movie.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-12: states without a time leave it out of the label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.paused, null);
    expect(
      find.bySemanticsLabel('Now playing: $barTitle. Paused. Opens the movie.'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-12: only a label change is announced', (tester) async {
    final announced = recordAnnouncements(tester);
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(12));

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(11));
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(10));
    expect(announced, isEmpty);

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(9));
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(8));
    expect(announced, ['Jump scare now']);
  });

  testWidgets('AC-13: the card is a 328 x 58 dp+ target inside its margins', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    final card = tester.getRect(_card);
    expect(card.width, greaterThanOrEqualTo(phoneWidth - 2 * 16));
    expect(card.height, greaterThanOrEqualTo(AppSizes.nowPlayingBarHeight));
    expect(_margins(tester), const EdgeInsets.fromLTRB(16, 12, 16, 10));
    final node = tester.getSemantics(find.bySemanticsLabel(_playingLabel));
    expect(node.rect.size, card.size);
    semantics.dispose();
  });

  testWidgets('AC-13: tapping in a margin does nothing', (tester) async {
    var taps = 0;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      onTap: () => taps++,
    );
    final bar = tester.getRect(find.byType(NowPlayingBar));

    for (final point in [
      bar.topLeft + const Offset(10, 30),
      bar.topCenter + const Offset(0, 6),
      bar.bottomCenter - const Offset(0, 6),
      bar.topRight + const Offset(-10, 30),
    ]) {
      await tester.tapAt(point);
    }

    expect(taps, 0);
  });

  testWidgets('AC-13: at 2x text the card grows, margins stay, no overflow', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    final normalHeight = tester.getSize(_card).height;

    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_card).height, greaterThan(normalHeight));
    expect(_margins(tester), const EdgeInsets.fromLTRB(16, 12, 16, 10));
    expect(tester.widget<Text>(find.text(barTitle)).maxLines, 1);
  });

  for (final MapEntry(key: name, value: (status, countdown))
      in _states.entries) {
    // The imminent time is large text (26 dp bold), so WCAG asks 3:1 of it.
    testWidgets('AC-13: text in the $name state reaches 4.5:1, or 3:1 for '
        'the large imminent time', (tester) async {
      await pumpBar(tester, status, countdown);
      await tester.pumpAndSettle();
      final scheme = barScheme(tester);

      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(NowPlayingBar),
          matching: find.byType(Text),
        ),
      )) {
        final color = text.style?.color ?? scheme.onSurface;
        final minimum = color == scheme.error ? 3.0 : 4.5;
        for (final fill in glassBackdropsOf(GlassTint.accent)) {
          expect(
            contrastRatio(color, fill),
            greaterThanOrEqualTo(minimum),
            reason: '"${text.data}"',
          );
        }
      }
    });
  }

  for (final MapEntry(key: name, value: (status, countdown))
      in _states.entries) {
    testWidgets('#282 AC-1, AC-2: the $name state meets the tap target size '
        'and label guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpBar(tester, status, countdown);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('AC-14: pressing shows surfaceHigh and tapping is silent', (
    tester,
  ) async {
    var taps = 0;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      onTap: () => taps++,
    );
    final calls = recordPlatformCalls(tester);

    final bar = find.byType(NowPlayingBar);
    expect(silentInkIn(tester, bar).enableFeedback, isFalse);
    final press = await tester.startGesture(tester.getCenter(bar));
    await tester.pumpAndSettle();
    expect(
      paintedFillColor(tester, pressedFillIn(bar, first: true)),
      barScheme(tester).surfaceContainerHighest,
    );
    await press.up();
    await tester.pumpAndSettle();

    await tester.tap(bar);
    await tester.pumpAndSettle();

    expect(taps, 2);
    expect(calls, isEmpty, reason: 'no haptic and no system sound');
  });
}
