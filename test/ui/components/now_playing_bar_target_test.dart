import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';

import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

final _card = find.byType(GlassSurface);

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
  testWidgets('AC-13: the card is a 328 x 58 dp+ target inside its margins', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    final card = tester.getRect(_card);
    expect(card.width, greaterThanOrEqualTo(phoneWidth - 2 * 16));
    expect(
      card.height,
      greaterThanOrEqualTo(AppNowPlayingLayout.nowPlayingBarHeight),
    );
    expect(_margins(tester), const EdgeInsets.fromLTRB(16, 12, 16, 10));
    final node = tester.getSemantics(find.bySemanticsLabel(playingLabel));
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
      in barStates.entries) {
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
}
