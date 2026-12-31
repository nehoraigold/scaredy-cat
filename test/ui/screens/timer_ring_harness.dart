import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';

import '../app_harness.dart';
import 'movie_timer_harness.dart';

/// The mockups' phone, at 1x text.
const mockupSize = Size(390, 844);

/// Starts [movie]'s timer on the mockups' phone at [textScale] and moves it
/// to [elapsed].
Future<AppHarness> startOnMockupPhone(
  WidgetTester tester,
  Movie movie, {
  Duration elapsed = Duration.zero,
  double textScale = 1,
}) {
  useSurface(tester, mockupSize, textScale: textScale);
  return startTimer(tester, movie, elapsed: elapsed);
}

PlaybackController timerPlayback(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// The painter the ring is drawn with right now.
TimerRingPainter ringPainter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is CustomPaint && widget.painter is TimerRingPainter,
              ),
            )
            .painter!
        as TimerRingPainter;

/// [text] inside the readout.
Finder inReadout(Finder text) =>
    find.descendant(of: find.byType(ScareCountdownHero), matching: text);

/// The style [text] is drawn in, after every ancestor style is merged.
TextStyle drawnStyle(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  return paragraph.text.style!;
}
