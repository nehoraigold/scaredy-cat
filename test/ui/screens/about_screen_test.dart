import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../material_app_harness.dart';
import 'about_screen_harness.dart';

const _copy =
    'This app was created by Ori Gold after being dragged kicking and '
    'screaming to countless scary movies by his partner.';

void main() {
  testWidgets('AC-17: shows the About heading and the body text', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    expect(find.text('About'), findsOneWidget);
    expect(
      find.textContaining('dragged kicking and screaming'),
      findsOneWidget,
    );
  });

  testWidgets('AC-1: the heading and the copy are unchanged word for word', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    expect(find.text('About'), findsOneWidget);
    expect(find.text(_copy), findsOneWidget);
  });

  testWidgets('#204 AC-14, #248: the body is aboutBodyTop below the header, '
      'in by headingInset, and aboutBodyBottom above the cat', (tester) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    final header = tester.getRect(find.byType(ScreenHeader));
    final cat = tester.getRect(find.byType(ScaredyCatLogo));
    final body = tester.getRect(aboutBody);
    final screen = tester.getRect(find.byType(AboutScreen));

    expect(body.top - header.bottom, AppSpacing.aboutBodyTop);
    expect(cat.top - body.bottom, AppSpacing.aboutBodyBottom);
    const inset = AppSpacing.screenEdge + AppSpacing.headingInset;
    expect(body.left - screen.left, inset);
    expect(screen.right - body.right, inset);
  });

  testWidgets('AC-6: the content sits inside a SafeArea', (tester) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    expect(
      find.ancestor(
        of: find.byType(CustomScrollView),
        matching: find.byType(SafeArea),
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-9: AboutScreen', (tester) async {
    await expectRendersCleanly(tester, const AboutScreen(), find.text('About'));
  });
}
