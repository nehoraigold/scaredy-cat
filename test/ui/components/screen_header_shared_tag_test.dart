import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/text/whole_word_text.dart';

import 'component_harness.dart';

void main() {
  testWidgets('E-8: a header with no shared tag has no Hero', (tester) async {
    await pumpComponent(tester, const ScreenHeader(title: 'The Haunting'));
    expect(find.byType(Hero), findsNothing);
  });

  testWidgets('E-9: a shared tag wraps the back button and the title in one '
      'Hero each, with distinct tags', (tester) async {
    await pumpComponent(
      tester,
      const ScreenHeader(title: 'The Haunting', sharedTag: 'movie'),
    );

    final heroes = tester.widgetList<Hero>(find.byType(Hero)).toList();
    expect(heroes, hasLength(2));
    expect(heroes.first.tag, isNot(heroes.last.tag));
    for (final part in [GlassIconButton, WholeWordText]) {
      expect(
        find.ancestor(of: find.byType(part), matching: find.byType(Hero)),
        findsOneWidget,
      );
    }
  });
}
