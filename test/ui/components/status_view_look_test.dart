import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_no_movies_layout.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import '../find_logo.dart';
import '../large_text_phone.dart';
import '../material_app_harness.dart';
import 'component_harness.dart';

const _failure = MovieNetworkFailure();

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

void main() {
  testWidgets('AC-38: loading shows the peeking cat at logoStatus, '
      'centered', (tester) async {
    await pumpInMaterialApp(tester, const MovieListLoadingView());

    final cat = findLogo(LogoExpression.peeking, size: AppSizes.logoStatus);
    expect(cat, findsOneWidget);
    expect(tester.getSize(cat), const Size.square(128));
    final screen = tester.getRect(find.byType(MovieListLoadingView));
    expect(tester.getCenter(cat).dx, screen.center.dx);
  });

  testWidgets('AC-38: the error shows the frustrated cat at logoStatus, '
      'and Retry calls the loader once per tap', (tester) async {
    var retries = 0;
    await pumpInMaterialApp(
      tester,
      MovieLoadErrorView(_failure, onRetry: () => retries++),
    );

    expect(
      findLogo(LogoExpression.frustrated, size: AppSizes.logoStatus),
      findsOneWidget,
    );
    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    expect(retries, 1);
  });

  testWidgets('AC-39: the title and detail use statusTitle and statusDetail, '
      '8 dp apart, 16 dp under the leading widget', (tester) async {
    await pumpComponent(
      tester,
      const StatusView(
        leading: SizedBox.square(key: Key('cat'), dimension: 40),
        title: 'Title',
        detail: 'Detail',
      ),
    );

    final colors = appTheme(tester, find.byType(StatusView)).colorScheme;
    final title = _styleOf(tester, 'Title');
    expect(title.fontFamily, AppTypography.displayFamily);
    expect(title.fontSize, 24);
    expect(title.fontWeight, FontWeight.w600);
    expect(title.color, colors.onSurface);
    final detail = _styleOf(tester, 'Detail');
    expect(detail.fontSize, AppContentTypography.statusDetail.fontSize);
    expect(detail.color, colors.onSurfaceVariant);
    final cat = tester.getRect(find.byKey(const Key('cat')));
    final titleRect = tester.getRect(find.text('Title'));
    expect(titleRect.top - cat.bottom, AppSpacing.statusGap);
    expect(
      tester.getTopLeft(find.text('Detail')).dy - titleRect.bottom,
      AppSpacing.statusDetailGap,
    );
  });

  testWidgets('AC-39: the empty Movies list puts the confused cat '
      'AppNoMoviesLayout.top below the header', (tester) async {
    await pumpInMaterialApp(tester, const MoviesScreen());

    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect(view.alignment, Alignment.topCenter);
    final cat = findLogo(LogoExpression.confused, size: AppSizes.logoStatus);
    expect(
      tester.getTopLeft(cat).dy -
          tester.getBottomLeft(find.byType(AppHeader)).dy,
      AppNoMoviesLayout.top,
    );
  });

  testWidgets('AC-40: by default it centers, scrolls, keeps one live region '
      'and hides the leading widget', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const SizedBox(
        height: 400,
        child: StatusView(leading: Text('Cat'), title: 'T', detail: 'D'),
      ),
    );

    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect(view.alignment, Alignment.center);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.bySemanticsLabel('Cat'), findsNothing);
    expect(
      tester.getSemantics(find.text('T')),
      matchesSemantics(label: 'T\nD', isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('AC-41: at large text on a short phone the error scrolls to '
      'Retry', (tester) async {
    useLargeTextOnPhone(tester);
    tester.view.physicalSize = const Size(360, 480);
    var retries = 0;
    await pumpInMaterialApp(
      tester,
      MovieLoadErrorView(_failure, onRetry: () => retries++),
    );

    final retry = find.text(MovieLoadErrorView.retryLabel);
    await tester.scrollUntilVisible(retry, 100);
    await tester.tap(retry);

    expect(tester.takeException(), isNull);
    expect(retries, 1);
  });
}
