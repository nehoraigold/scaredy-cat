import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../fakes/sample_movies.dart';
import '../../app_harness.dart';
import '../golden_host.dart';
import '../golden_stage.dart';
import 'frame_capture.dart';

/// Shows the logo and text. `movies_screen_golden_test.dart` owns it.
const _movieListGolden = 'test/ui/golden/goldens/movies_list_1x.png';

const _sheetColor = Color(0xFF00FF00);

Future<void> _openSheet(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(backgroundColor: Colors.white)),
  );
  showModalBottomSheet<void>(
    context: tester.element(find.byType(Scaffold)),
    builder: (context) => const SizedBox(
      height: 200,
      width: double.infinity,
      child: ColoredBox(color: _sheetColor),
    ),
  ).ignore();
  await tester.pumpAndSettle();
}

(num, num, num) _colorAt(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  return (pixel.r, pixel.g, pixel.b);
}

void main() {
  testOnGoldenStage(
    'AC-6: a frame has the same pixels as the golden of the same state',
    skip: !rendersGoldens(Platform.operatingSystem),
    body: (tester) async {
      await AppHarness(SampleMovies.two).pump(tester);
      await tester.pumpAndSettle();

      final frame = await captureFrame(tester);

      final golden = img.decodePng(File(_movieListGolden).readAsBytesSync())!;
      expect((frame.width, frame.height), (golden.width, golden.height));
      expect(frame.toUint8List(), golden.convert(numChannels: 4).toUint8List());
    },
  );

  testOnGoldenStage(
    'AC-7: a frame includes an open sheet and its scrim',
    body: (tester) async {
      await _openSheet(tester);

      final frame = await captureFrame(tester);

      expect(_colorAt(frame, 180, 600), (0, 255, 0));
      final (red, green, blue) = _colorAt(frame, 180, 100);
      expect([red, green, blue], everyElement(inExclusiveRange(0, 200)));
    },
  );
}
