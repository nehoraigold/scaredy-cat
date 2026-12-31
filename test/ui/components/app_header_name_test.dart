import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import 'component_harness.dart';

const _otherTertiary = Color(0xFF00C853);
final _header = find.byType(AppHeader);
final _name = find.descendant(of: _header, matching: find.byType(RichText));

/// The heading's own spans: the lead, then the accent child.
(TextSpan, TextSpan) _spans(WidgetTester tester) {
  final text = tester.widget<Text>(
    find.descendant(of: _header, matching: find.byType(Text)),
  );
  final lead = text.textSpan! as TextSpan;
  return (lead, lead.children!.single as TextSpan);
}

void main() {
  testWidgets('AC-1: the heading reads ScaredyCat in mixed case', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader());

    expect(tester.widget<RichText>(_name).text.toPlainText(), appName);
    expect(find.text(appName.toUpperCase(), findRichText: true), findsNothing);
  });

  testWidgets('#199 AC-11: Scaredy inherits the text color, Cat is tertiary', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader());

    final (lead, accent) = _spans(tester);
    expect(lead.text, appNameLead);
    expect(lead.style?.color, isNull);
    expect(accent.text, appNameAccent);
    expect(accent.style?.color, appTheme(tester, _header).colorScheme.tertiary);
  });

  testWidgets('AC-3: the accent color comes from the theme', (tester) async {
    await pumpComponent(tester, const AppHeader());
    expect(_spans(tester).$2.style?.color, AppColors.nameAccent);

    final base = AppTheme.build();
    await tester.pumpWidget(
      MaterialApp(
        theme: base.copyWith(
          colorScheme: base.colorScheme.copyWith(tertiary: _otherTertiary),
        ),
        home: const Scaffold(body: AppHeader()),
      ),
    );
    await tester.pumpAndSettle();
    expect(_spans(tester).$2.style?.color, _otherTertiary);
  });

  testWidgets('AC-5: exactly one header node, labeled ScaredyCat', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const AppHeader());

    expect(find.semantics.byFlag(SemanticsFlag.isHeader), findsOne);
    expect(
      tester.getSemantics(_name),
      isSemantics(label: appName, isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-6: no node says Scaredy or Cat alone', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const AppHeader());

    expect(find.bySemanticsLabel(appName), findsOneWidget);
    expect(find.bySemanticsLabel(appNameLead), findsNothing);
    expect(find.bySemanticsLabel(appNameAccent), findsNothing);
    semantics.dispose();
  });

  testWidgets('AC-9: at 2x text the name scales down on one line', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader(), textScale: 2);

    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(_name);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.getRect(_name).width, lessThan(paragraph.size.width));
  });
}
