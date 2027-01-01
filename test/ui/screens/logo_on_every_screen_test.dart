import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../architecture/source_file.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../golden/golden_frame.dart';
import 'about_screen_harness.dart';
import 'movies_screen_harness.dart';

const _sizesFile = 'ui/theme/app_sizes.dart';
const _headerFile = 'ui/components/screen_parts/app_header.dart';

Future<void> _pumpApp(WidgetTester tester, {String? search}) async {
  await AppHarness(SampleMovies.two).pump(tester);
  if (search == null) return;
  await searchMovies(tester, search);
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
    await openAboutFromSettings(tester);
  },
};

final _noFurPaths = {
  for (final expression in LogoExpression.values) expression.assetPath,
};

Iterable<String> _svgAssetPaths(WidgetTester tester) => tester
    .widgetList<SvgPicture>(find.byType(SvgPicture))
    .map((picture) => (picture.bytesLoader as SvgAssetLoader).assetName);

/// The first fill painted behind [logo], a [Color] or a [Gradient], or `null`
/// if nothing paints one.
Object? _fillBehind(Element logo) {
  Object? fill;
  logo.visitAncestorElements((ancestor) {
    fill = switch (ancestor.widget) {
      Material(:final type) when type == MaterialType.transparency => null,
      Material(:final color) => color,
      ColoredBox(:final color) => color,
      DecoratedBox(decoration: BoxDecoration(:final Gradient gradient)) =>
        gradient,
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

/// The header's mark, About's hero, or (#218) the Movies status cat.
double _sizeOf(Element logo, String state) {
  if (_isInHeader(logo)) return AppSizes.logoMark;
  return state == 'About' ? AppSizes.logoHero : AppSizes.logoStatus;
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

    // #199: the background gradient is allowed too, but never a card or a
    // light fill.
    testWidgets('#169 AC-3, AC-11: $name keeps its sizes, on background', (
      tester,
    ) async {
      await pumpState(tester);

      final logos = find.byType(ScaredyCatLogo).evaluate();
      expect(logos, isNotEmpty);
      for (final logo in logos) {
        expect((logo.widget as ScaredyCatLogo).size, _sizeOf(logo, name));
        expect(
          _fillBehind(logo),
          anyOf(
            Theme.of(logo).colorScheme.surface,
            AppLook.standard.gradients.background,
          ),
        );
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
