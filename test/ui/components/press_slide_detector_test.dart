import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/buttons/press_slide_detector.dart';

/// Records what it's told.
class _RecordedSlide implements HoldSlide {
  final heard = <Object>[];

  @override
  void moveTo(Offset globalPosition) => heard.add(globalPosition);

  @override
  void release() => heard.add('released');

  @override
  void cancel() => heard.add('cancelled');
}

const _start = Offset(100, 100);
const _next = Offset(101, 100);
const _onOtherTarget = Offset(100, 500);

/// Fills the screen with a detector over two tap targets, one above the other,
/// and returns how many times they were tapped.
Future<int Function()> _pump(WidgetTester tester, HoldStart onPress) async {
  var taps = 0;
  final target = Expanded(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => taps++,
      child: const SizedBox.expand(),
    ),
  );
  await tester.pumpWidget(
    PressSlideDetector(
      onPress: onPress,
      child: Column(
        textDirection: TextDirection.ltr,
        children: [target, target],
      ),
    ),
  );
  return () => taps;
}

void main() {
  testWidgets('tells the slide where the finger is from touch-down to lift, '
      'and the child is never tapped', (tester) async {
    final slide = _RecordedSlide();
    final taps = await _pump(tester, () => slide);

    final finger = await tester.startGesture(_start);
    expect(slide.heard, [_start]);
    await finger.moveTo(_next);
    await finger.up();

    expect(slide.heard, [_start, _next, 'released']);
    expect(taps(), 0);
  });

  testWidgets('cancels the slide when the system takes the touch away', (
    tester,
  ) async {
    final slide = _RecordedSlide();
    await _pump(tester, () => slide);

    final finger = await tester.startGesture(_start);
    await finger.cancel();

    expect(slide.heard, [_start, 'cancelled']);
  });

  testWidgets('leaves a finger with no slide to the child', (tester) async {
    final taps = await _pump(tester, () => null);

    await tester.tapAt(_start);

    expect(taps(), 1);
  });

  testWidgets('follows one finger at a time, and the next once it lifts', (
    tester,
  ) async {
    final slides = <_RecordedSlide>[];
    final taps = await _pump(tester, () {
      slides.add(_RecordedSlide());
      return slides.last;
    });

    final first = await tester.startGesture(_start);
    await tester.tapAt(_onOtherTarget);
    expect(slides, hasLength(1));
    expect(taps(), 1);
    await first.up();
    await tester.tapAt(_onOtherTarget);

    expect(slides.map((slide) => slide.heard), [
      [_start, 'released'],
      [_onOtherTarget, 'released'],
    ]);
    expect(taps(), 1);
  });
}
