import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';

/// Parses every logo SVG for real, outside the fake clock, so a golden shows
/// the cat instead of the empty box it reserves while loading (why: #159).
///
/// The parsed bytes stay in flutter_svg's cache, which `ScaredyCatLogo` reads
/// with the same key.
Future<void> precacheLogos(WidgetTester tester) => tester.runAsync(
  () => Future.wait([
    for (final expression in LogoExpression.values)
      SvgAssetLoader(expression.assetPath).loadBytes(null),
  ]),
);
