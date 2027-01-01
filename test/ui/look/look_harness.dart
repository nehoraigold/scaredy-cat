
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../app_harness.dart';
import '../golden/precache_logos.dart';
import '../press_look_probe.dart';
import '../screens/movie_timer_harness.dart' show phone, useSurface;
import 'look_switch_app.dart';
import 'made_up_palette.dart';

/// An [AppHarness] whose app can change its look while it runs.
class LookHarness extends AppHarness {
  LookHarness(super.movies, {AppLook? look, super.preferenceStore})
    : look = ValueNotifier(look ?? AppLook.standard);

  LookHarness.reading(super.reader, {AppLook? look, super.preferenceStore})
    : look = ValueNotifier(look ?? AppLook.standard),
      super.reading();

  final ValueNotifier<AppLook> look;

  @override
  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(LookSwitchApp(app: build(), look: look));
    await tester.pump();
  }

  /// Switches to [next] and gives the app one frame to show it.
  Future<void> switchTo(WidgetTester tester, AppLook next) async {
    look.value = next;
    await tester.pump();
  }
}

/// Starts an app in the given look and drives it to one state.
typedef ReachState = Future<LookHarness> Function(
  WidgetTester tester,
  AppLook look,
);

/// The whole app, as it's painted now.
Future<Uint8List> appPixels(WidgetTester tester) =>
    paintedPixels(tester, find.byType(MaterialApp));

/// Fails, saying how much differs, unless [actual] and [expected] are the
/// same picture.
void expectSamePicture(Uint8List actual, Uint8List expected, {String? reason}) {
  if (listEquals(actual, expected)) return;
  final width = phone.width.toInt();
  final different = [
    for (var i = 0; i < actual.length && i < expected.length; i += 4)
      if (actual.buffer.asByteData().getUint32(i) !=
          expected.buffer.asByteData().getUint32(i))
        (i ~/ 4 % width, i ~/ 4 ~/ width),
  ];
  fail(
    '${reason ?? 'the picture'}: ${different.length} pixels differ, from '
    '${different.firstOrNull} to ${different.lastOrNull}',
  );
}

/// Checks that the state [reach] drives to, switched to the made-up look, is
/// one frame later the picture of an app that had that look all along. Then
/// that switching back restores the first picture, also in one frame.
Future<void> expectSwitchesInOneFrame(
  WidgetTester tester,
  ReachState reach,
) async {
  useSurface(tester, phone, textScale: 1);
  await precacheLogos(tester);
  final app = await reach(tester, AppLook.standard);
  final before = await appPixels(tester);

  await app.switchTo(tester, madeUpLook);
  final switched = await appPixels(tester);
  await app.switchTo(tester, AppLook.standard);
  final back = await appPixels(tester);
  await app.unmount(tester);

  final fresh = await reach(tester, madeUpLook);
  await tester.pump();
  final expected = await appPixels(tester);
  await fresh.unmount(tester);

  expect(listEquals(switched, before), isFalse, reason: 'nothing changed');
  expectSamePicture(switched, expected, reason: 'after one frame');
  expectSamePicture(back, before, reason: 'switched back');
  expect(tester.takeException(), isNull);
}
