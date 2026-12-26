import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../architecture/source_file.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../golden/golden_frame.dart';

const _sizesFile = 'ui/theme/app_sizes.dart';
const _headerFile = 'ui/components/app_header.dart';

Future<void> _pumpApp(WidgetTester tester, {String? search}) async {
  await AppHarness(SampleMovies.two).pump(tester);
  if (search == null) return;
  await tester.enterText(find.byType(SearchBar), search);
  await tester.pump();
}

/// Every screen state that shows a cat, pumped with the app's real theme.
final _states = <String, Future<void> Function(WidgetTester)>{
  'Movies list': _pumpApp,
  'Movies empty': (tester) => _pumpApp(tester, search: 'zzz'),
  'Movies loading': (tester) =>
      tester.pumpWidget(const GoldenFrame(MovieListLoadingView())),
  'Movies error': (tester) => tester.pumpWidget(
    GoldenFrame(MovieLoadErrorView(const MovieDataFailure(), onRetry: () {})),
  ),
  'About': (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
  },
};

final _noFurPaths = {
  for (final expression in LogoExpression.values) expression.assetPath,
};

Iterable<String> _svgAssetPaths(WidgetTester tester) => tester
    .widgetList<SvgPicture>(find.byType(SvgPicture))
    .map((picture) => (picture.bytesLoader as SvgAssetLoader).assetName);

/// The first fill painted behind [logo], or `null` if nothing paints one.
/// A gradient counts as transparent, so it never passes for the background.
Color? _fillBehind(Element logo) {
  Color? fill;
  logo.visitAncestorElements((ancestor) {
    fill = switch (ancestor.widget) {
      Material(:final type) when type == MaterialType.transparency => null,
      Material(:final color) => color,
      ColoredBox(:final color) => color,
      DecoratedBox(decoration: BoxDecoration(gradient: _?)) =>
        Colors.transparent,
      DecoratedBox(decoration: BoxDecoration(:final color)) => color,
      _ => null,
    };
    return fill == null;
  });
  return fill;
}

bool _isInHeader(Element logo) {
  var inHeader = false;
  logo.visitAncestorElements((ancestor) {
    inHeader = ancestor.widget is AppHeader;
    return !inHeader;
  });
  return inHeader;
}

void main() {
  for (final MapEntry(key: name, value: pumpState) in _states.entries) {
    testWidgets('#169 AC-7: $name shows only no-fur logo assets', (
      tester,
    ) async {
      await pumpState(tester);

      final paths = _svgAssetPaths(tester).toList();
      expect(paths, isNotEmpty);
      expect(_noFurPaths, containsAll(paths));
    });

    testWidgets('#169 AC-3, AC-11: $name keeps its sizes, on background', (
      tester,
    ) async {
      await pumpState(tester);

      final logos = find.byType(ScaredyCatLogo).evaluate();
      expect(logos, isNotEmpty);
      for (final logo in logos) {
        final size = _isInHeader(logo) ? AppSizes.logoMark : AppSizes.logoHero;
        expect((logo.widget as ScaredyCatLogo).size, size);
        expect(_fillBehind(logo), Theme.of(logo).colorScheme.surface);
      }
    });
  }

  test('#169 AC-3: only AppHeader uses logoMark', () {
    final users = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.libPath != _sizesFile && file.source.contains('logoMark'))
          file.libPath,
    ];

    expect(users, [_headerFile]);
  });
}
