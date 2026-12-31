import 'package:flutter_test/flutter_test.dart';

/// One frame at 60 Hz.
const oneFrame = Duration(milliseconds: 16);

/// Pumps until nothing is animating, running [check] after every frame.
Future<void> pumpEachFrame(WidgetTester tester, void Function() check) async {
  do {
    await tester.pump(oneFrame);
    check();
  } while (tester.hasRunningAnimations);
}
