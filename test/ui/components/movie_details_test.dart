import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_line.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import 'component_harness.dart';

const _yearAndRuntime = MovieDetailLine(
  visible: '1963 · 1 h 52 min',
  spoken: '1963, 1 hour 52 minutes',
);
const _director = MovieDetailLine(
  visible: 'Directed by Robert Wise',
  spoken: 'Directed by Robert Wise',
);

void main() {
  testWidgets('AC-15, #217 AC-10: each line is start-aligned muted '
      'detailLine text with its own label', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox(
        width: phoneWidth,
        child: MovieDetails([_yearAndRuntime, _director]),
      ),
    );

    for (final line in [_yearAndRuntime, _director]) {
      final text = find.text(line.visible);
      expect(tester.widget<Text>(text).textAlign, TextAlign.start);
      expect(
        tester.widget<Text>(text).style,
        AppContentTypography.detailLine.copyWith(
          color: appTheme(tester, text).colorScheme.onSurfaceVariant,
        ),
      );
      expect(tester.getTopLeft(text).dx, 0);
      expect(find.bySemanticsLabel(line.spoken), findsOneWidget);
    }
    expect(find.bySemanticsLabel(RegExp('·')), findsNothing);
  });

  testWidgets('AC-15: the two lines sit with no gap between them', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const MovieDetails([_yearAndRuntime, _director]),
    );

    final firstBottom = tester.getBottomLeft(
      find.text(_yearAndRuntime.visible),
    );
    final secondTop = tester.getTopLeft(find.text(_director.visible));
    expect(secondTop.dy, firstBottom.dy);
  });

  testWidgets('AC-16: one line renders alone, with no empty second line', (
    tester,
  ) async {
    await pumpComponent(tester, const MovieDetails([_director]));

    expect(find.byType(Text), findsOneWidget);
    expect(find.text(_director.visible), findsOneWidget);
  });

  testWidgets('AC-17: a long director name wraps at 2x text', (tester) async {
    const longName = MovieDetailLine(
      visible: 'Directed by Apichatpong Weerasethakul and Guillermo del Toro',
      spoken: 'Directed by Apichatpong Weerasethakul and Guillermo del Toro',
    );

    await pumpComponent(tester, const MovieDetails([longName]), textScale: 2);

    expect(tester.takeException(), isNull);
    final lineHeight = tester.getSize(find.text(longName.visible)).height;
    expect(
      lineHeight,
      greaterThan(2 * AppTypography.textTheme.bodyLarge!.fontSize!),
    );
  });
}
