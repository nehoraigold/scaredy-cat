import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../components/component_harness.dart';
import '../find_logo.dart';
import '../material_app_harness.dart';

const _narrowPhone = Size(200, 640);
const _smallPhone = Size(320, 480);
final _headerName = find.descendant(
  of: find.byType(AppHeader),
  matching: find.byType(RichText),
);

void _useSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void _expectHeaderFits(WidgetTester tester, double width) {
  final mark = findLogo(LogoExpression.normal);
  expect(tester.takeException(), isNull);
  expect(tester.getSize(mark), const Size.square(AppSizes.logoMark));
  final paragraph = tester.renderObject<RenderParagraph>(_headerName);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(tester.getRect(_headerName).right, lessThanOrEqualTo(width));
}

void main() {
  testWidgets('#159, #169 E-1: at 2x text the name fits beside the mark', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader(), textScale: 2);

    _expectHeaderFits(tester, phoneWidth);
  });

  testWidgets('#159 E-1: the header fits a 200 px phone at 2x text', (
    tester,
  ) async {
    _useSurface(tester, _narrowPhone);
    await pumpInMaterialApp(tester, const AppHeader());

    _expectHeaderFits(tester, _narrowPhone.width);
  });

  testWidgets('#159 E-2, E-7: the error at 2x text scrolls with the cat', (
    tester,
  ) async {
    _useSurface(tester, _smallPhone);
    const failure = MovieNetworkFailure();
    await pumpInMaterialApp(
      tester,
      MovieLoadErrorView(failure, onRetry: () {}),
    );

    final cat = findLogo(LogoExpression.frustrated);
    final title = find.text(MovieLoadFailureMessage.of(failure).title);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(cat), const Size.square(AppSizes.logoStatus));
    expect(tester.getBottomLeft(cat).dy, lessThan(tester.getTopLeft(title).dy));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(MovieLoadErrorView.retryLabel),
      100,
    );
    expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);
  });
}
