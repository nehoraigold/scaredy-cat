import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'motion_recorder.dart';

/// A white box on black that moves [distance] to the right at a steady speed
/// for [duration] after a tap.
class MovingBox extends StatefulWidget {
  const MovingBox({super.key});

  static const surface = Size(240, 40);
  static const distance = 200;
  static const duration = Duration(milliseconds: 400);

  /// How far along the box is in [image], in pixels.
  static int positionIn(img.Image image) {
    final middle = image.height ~/ 2;
    return Iterable<int>.generate(image.width)
        .firstWhere((x) => image.getPixel(x, middle).r > 127);
  }

  @override
  State<MovingBox> createState() => _MovingBoxState();
}

class _MovingBoxState extends State<MovingBox>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(
    vsync: this,
    duration: MovingBox.duration,
  );

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _move.forward,
      child: ColoredBox(
        color: const Color(0xFF000000),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _move,
            builder: (context, child) => Transform.translate(
              offset: Offset(_move.value * MovingBox.distance, 0),
              child: child,
            ),
            child: const SizedBox.square(
              dimension: 20,
              child: ColoredBox(color: Color(0xFFFFFFFF)),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> pumpBox(WidgetTester tester) =>
    tester.pumpWidget(const MovingBox());

/// Shows the box at rest for 600 ms, its whole motion, then its end for 1 s.
/// The holds differ, so a duration on the wrong frame shows.
Future<void> moveBoxBetweenHolds(MotionRecorder motion) async {
  await motion.hold(const Duration(milliseconds: 600));
  await motion.tester.tap(find.byType(MovingBox));
  await motion.record(MovingBox.duration);
  await motion.hold(const Duration(seconds: 1));
}
