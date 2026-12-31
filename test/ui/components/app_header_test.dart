import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'component_harness.dart';

final _header = find.byType(AppHeader);
final _name = find.descendant(of: _header, matching: find.byType(RichText));

void main() {
  testWidgets('AC-15: shows the name in the display style', (tester) async {
    await pumpComponent(tester, const AppHeader());

    final text = tester.widget<Text>(
      find.descendant(of: _header, matching: find.byType(Text)),
    );
    expect(text.style, appTheme(tester, _header).textTheme.displaySmall);
  });

  testWidgets('AC-16: is a heading that screen readers say as appName', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const AppHeader());

    expect(
      tester.getSemantics(_name),
      isSemantics(label: appName, isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-17: has no bitmap image and fits a phone at 2x text', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader(), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(of: _header, matching: find.byType(Image)),
      findsNothing,
    );
    final paragraph = tester.renderObject<RenderParagraph>(_name);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.getRect(_header).right, lessThanOrEqualTo(phoneWidth));
  });

  testWidgets('AC-20: keeps the one-word name on one line at 2x text', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader(), textScale: 2);

    final paragraph = tester.renderObject<RenderParagraph>(_name);
    final lineTops = paragraph
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: appName.length),
        )
        .map((box) => box.top)
        .toSet();
    expect(lineTops, hasLength(1));
    expect(tester.getRect(_name).right, lessThanOrEqualTo(phoneWidth));
  });

  testWidgets('AC-18: appName is the one home of the app title', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(appName, 'ScaredyCat');
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).title, appName);
  });
}
