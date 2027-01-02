import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

import '../../../fakes/sample_movies.dart';
import '../../app_harness.dart';
import '../golden_stage.dart';
import 'decoded_gif.dart';
import 'motion_frame.dart';
import 'motion_gif.dart';
import 'motion_recorder.dart';

/// How far apart [a] and [b] are, averaged over every channel of every pixel.
double _averageDifference(Image a, Image b) {
  var total = 0.0;
  for (final pixel in a) {
    total += _differences(pixel, b.getPixel(pixel.x, pixel.y)).reduce(_sum);
  }
  return total / (a.width * a.height * 3);
}

num _sum(num a, num b) => a + b;

List<num> _differences(Pixel a, Pixel b) => [
  (a.r - b.r).abs(),
  (a.g - b.g).abs(),
  (a.b - b.b).abs(),
];

/// Whether any channel of any pixel differs.
bool _differ(Image a, Image b) => _averageDifference(a, b) > 0;

Future<MotionRecorder> _recordSlideToSettings(WidgetTester tester) async {
  final motion = MotionRecorder(tester, slowdown: 1);
  await motion.hold(MotionRecorder.frameShown);
  await tester.tap(find.text('Settings'));
  await motion.record(const Duration(milliseconds: 400));
  return motion;
}

void main() {
  testOnGoldenStage(
    'AC-8: the slide from Movies to Settings plays at its real duration',
    body: (tester) async {
      await AppHarness(SampleMovies.two).pump(tester);
      await tester.pumpAndSettle();

      final motion = await _recordSlideToSettings(tester);

      final gif = await DecodedGif.of(tester, encodeMotionGif(motion.frames));
      final images = [for (final frame in gif.frames) frame.image];
      final between = images.where(
        (image) => _differ(image, images.first) && _differ(image, images.last),
      );
      // AppMotion.move is 250 ms, so 12 frames of 20 ms show it under way. Its
      // curve may move the last few by less than a pixel.
      expect(between.length, inInclusiveRange(8, 12));
    },
  );

  testOnGoldenStage(
    'AC-9: the GIF keeps the colors of a themed screen',
    body: (tester) async {
      await AppHarness(SampleMovies.two).pump(tester);
      await tester.pumpAndSettle();
      final motion = MotionRecorder(tester, slowdown: 1);
      await motion.hold(MotionRecorder.frameShown);
      final source = motion.frames.single.image;

      final gif = await DecodedGif.of(tester, encodeMotionGif(motion.frames));

      final shown = gif.frames.single.image;
      expect(_averageDifference(source, shown), lessThanOrEqualTo(4));
      expect(
        _differences(source.getPixel(4, 480), shown.getPixel(4, 480)),
        everyElement(lessThanOrEqualTo(8)),
      );
    },
  );

  test('AC-15: no frames make no GIF', () {
    expect(() => encodeMotionGif(<MotionFrame>[]), throwsArgumentError);
  });
}
