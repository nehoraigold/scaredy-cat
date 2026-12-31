import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_line.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../find_back_button.dart';
import '../find_glyph.dart';
import '../large_text_phone.dart';
import 'component_harness.dart';

// Short, so the test font's wide glyphs never shrink it to fit.
const _title = 'Us';
const _details = [
  MovieDetailLine(visible: '2018 · 2 h 7 min', spoken: '2018, 2 hours 7 min'),
  MovieDetailLine(
    visible: 'Directed by Ari Aster',
    spoken: 'Directed by Ari Aster',
  ),
];

/// Pushes a route holding [header] over a home screen that shows 'Home'.
Future<void> _pushHeader(WidgetTester tester, ScreenHeader header) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(body: SafeArea(child: header)),
              ),
            ),
            child: const Text('Home'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Home'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('#217 AC-8: a 48 dp glass back button labeled Back pops the '
      'route once', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pushHeader(tester, const ScreenHeader(title: _title));
    final backLabel = MaterialLocalizations.of(tester.element(screenBackButton))
        .backButtonTooltip;

    expect(tester.getSize(screenBackButton), const Size.square(48));
    expect(AppSizes.backButton, 48);
    expect(findGlyph(AppGlyph.back), findsOneWidget);
    expect(
      tester.getSize(findGlyph(AppGlyph.back)),
      const Size.square(AppSizes.dockIcon),
    );
    expect(
      tester.getSemantics(screenBackButton),
      isSemantics(isButton: true, hasTapAction: true, label: backLabel),
    );
    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    expect(find.byType(ScreenHeader), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('#217 AC-9: on a route that can\'t pop, the back button does '
      'nothing and nothing throws', (tester) async {
    await pumpComponent(tester, const ScreenHeader(title: _title));

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ScreenHeader), findsOneWidget);
  });

  testWidgets('#217 AC-8: the title is start-aligned headlineLarge, '
      '14 dp after the button, with 7 dp above it', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox(
        width: phoneWidth,
        child: ScreenHeader(title: _title),
      ),
    );
    final title = find.text(_title);
    final text = tester.widget<Text>(title);

    expect(text.style, appTheme(tester, title).textTheme.headlineLarge);
    expect(text.textAlign, TextAlign.start);
    expect(
      tester.getTopLeft(title).dx - tester.getTopRight(screenBackButton).dx,
      AppSpacing.headerGap,
    );
    expect(AppSpacing.headerGap, 14);
    expect(
      tester.getTopLeft(title).dy - tester.getTopLeft(screenBackButton).dy,
      AppSpacing.titleVertical,
    );
    expect(AppSpacing.titleVertical, 7);
  });

  testWidgets('#217 AC-10: details show under the title in detailLine, '
      '2 dp below its padding', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox(
        width: phoneWidth,
        child: ScreenHeader(title: _title, details: _details),
      ),
    );
    final details = find.byType(MovieDetails);
    final firstLine = find.text(_details.first.visible);

    expect(details, findsOneWidget);
    expect(
      tester.widget<Text>(firstLine).style?.fontSize,
      AppContentTypography.detailLine.fontSize,
    );
    expect(
      tester.getTopLeft(details).dy -
          tester.getBottomLeft(find.text(_title)).dy,
      AppSpacing.titleVertical + AppSpacing.detailTop,
    );
    expect(AppSpacing.detailTop, 2);
  });

  testWidgets('#217 AC-10: with no details, nothing shows and no gap is '
      'added', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox(
        width: phoneWidth,
        child: ScreenHeader(title: _title),
      ),
    );

    expect(find.byType(MovieDetails), findsNothing);
    expect(
      tester.getBottomLeft(find.byType(ScreenHeader)).dy -
          tester.getBottomLeft(find.text(_title)).dy,
      AppSpacing.titleVertical,
    );
  });

  testWidgets('#217 AC-11: a long title at large text never breaks mid-word, '
      'ellipsizes at maxLines, and the button stays 48 dp and tappable', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    const title = 'Supercalifragilisticexpialidocious and the Night Visitors';
    var pops = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: PopScope(
          canPop: false,
          onPopInvokedWithResult: (_, _) => pops++,
          child: const Scaffold(
            body: SafeArea(child: ScreenHeader(title: title, maxLines: 1)),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.text(title));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(
      tester.getSize(find.byType(GlassIconButton)),
      const Size.square(AppSizes.backButton),
    );
    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    expect(pops, 1, reason: 'the tap reached Navigator.maybePop');
  });

  testWidgets('#217 AC-11: the longest word fits on one line at large text', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    const title = 'Supercalifragilisticexpialidocious';
    await pumpComponent(
      tester,
      const SizedBox(
        width: phoneWidth,
        child: ScreenHeader(title: title),
      ),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
    final lineTops = paragraph
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: title.length),
        )
        .map((box) => box.top)
        .toSet();
    expect(lineTops, hasLength(1), reason: 'the one word stays on one line');
  });
}
