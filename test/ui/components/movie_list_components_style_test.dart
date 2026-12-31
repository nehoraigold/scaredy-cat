import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/sample_movies.dart';
import '../find_glyph.dart';
import 'component_harness.dart';

void main() {
  testWidgets('#218: the row draws no card of its own: white title, muted '
      'detail and the chevron glyph', (tester) async {
    final movie = SampleMovies.haunting;
    await pumpComponent(
      tester,
      MovieRow(movie: movie, showsScareCount: true, onTap: () {}),
    );
    final colors = appTheme(tester, find.byType(MovieRow)).colorScheme;

    expect(find.byType(AppCard), findsNothing);
    expect(find.byType(ListTile), findsNothing);
    expect(find.byType(CardRowInk), findsOneWidget);
    final title = tester.widget<Text>(find.text(movie.title)).style!;
    expect(title.fontSize, AppContentTypography.rowTitle.fontSize);
    expect(title.fontWeight, FontWeight.w600);
    expect(title.color, colors.onSurface);
    final detail = tester.widget<Text>(find.textContaining('jump scare'));
    expect(detail.style!.fontSize, AppContentTypography.rowDetail.fontSize);
    expect(detail.style!.color, colors.onSurfaceVariant);
    final chevron = tester.widget<GlyphIcon>(findGlyph(AppGlyph.rowChevron));
    expect(chevron.color, AppSurfaceColors.chevron);
    expect(chevron.size, const Size(9, 15));
  });

  testWidgets('#200 AC-13: the search field is a focused glass capsule at '
      'least dock high, with the hint', (tester) async {
    await pumpComponent(tester, MovieSearchField(onChanged: (_) {}));
    await tester.pump();

    final glass = find.descendant(
      of: find.byType(MovieSearchField),
      matching: find.byType(GlassSurface),
    );
    expect(
      tester.widget<GlassSurface>(glass).borderRadius,
      BorderRadius.circular(AppRadius.capsule),
    );
    expect(
      tester.getSize(find.byType(MovieSearchField)).height,
      greaterThanOrEqualTo(AppSizes.dock),
    );
    expect(find.text(MovieSearchField.hint), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  testWidgets('#199 AC-18: the heading is sentence case and a header', (
    tester,
  ) async {
    await pumpComponent(tester, const SectionHeading('All movies'));

    expect(find.text('All movies'), findsOneWidget);
    expect(find.text('ALL MOVIES'), findsNothing);
    expect(
      tester.getSemantics(find.byType(SectionHeading)),
      matchesSemantics(label: 'All movies', isHeader: true),
    );
  });

  testWidgets('a forwarded keystroke reaches onChanged', (tester) async {
    final typed = <String>[];
    await pumpComponent(tester, MovieSearchField(onChanged: typed.add));

    await tester.enterText(find.byType(TextField), 'alien');

    expect(typed, ['alien']);
  });
}
