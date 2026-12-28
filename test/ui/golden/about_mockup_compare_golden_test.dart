import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

import '../navigation/tab_state_harness.dart';
import '../screens/about_screen_harness.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

Future<void> _openAbout(WidgetTester tester, BuildInfo info) async {
  final app = await pumpMockupPhone(tester, buildInfo: info);
  await playConjuringThenLeave(tester, app);
  await tapTab(tester, AboutScreen.heading);
}

void main() {
  testGolden(
    '#204 AC-21: About, beside the about mockup (deleted in #204)',
    goldenFile: 'goldens/mockup/about.png',
    surface: mockupPhone,
    pumpState: (tester) => _openAbout(tester, mockupBuildInfo),
  );

  testGolden(
    '#204 AC-22: About with an unknown build, the same layout',
    goldenFile: 'goldens/mockup/about_unknown_build.png',
    surface: mockupPhone,
    pumpState: (tester) => _openAbout(tester, BuildInfo.unknown),
  );
}
