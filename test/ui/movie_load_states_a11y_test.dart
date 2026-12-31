import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import 'find_logo.dart';
import 'main_screen_harness.dart';

final _network = MovieLoadFailureMessage.of(const MovieNetworkFailure());

Future<void> _pumpFailed(WidgetTester tester) async {
  await tester.pumpWidget(
    MainScreenHarness(FakeMovieReader.failing(const MovieNetworkFailure())),
  );
  await tester.pump();
}

bool _isExcludedFromSemantics(WidgetTester tester, Finder finder) => tester
    .widgetList<ExcludeSemantics>(
      find.ancestor(of: finder, matching: find.byType(ExcludeSemantics)),
    )
    .any((widget) => widget.excluding);

void main() {
  testWidgets('AC-7: title and detail are one live region; the cat is hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpFailed(tester);

    expect(
      tester.getSemantics(find.text(_network.title)),
      isSemantics(
        label: '${_network.title}\n${_network.detail}',
        isLiveRegion: true,
      ),
    );
    final cat = findLogo(LogoExpression.frustrated);
    expect(_isExcludedFromSemantics(tester, cat), true);
    semantics.dispose();
  });

  testWidgets('AC-8: Try again is a PrimaryActionButton of at least 48 dp', (
    tester,
  ) async {
    await _pumpFailed(tester);

    final size = tester.getSize(find.byType(PrimaryActionButton));

    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('AC-9, #159 AC-3: loading shows the peeking cat and one line', (
    tester,
  ) async {
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));
    final cat = findLogo(LogoExpression.peeking, size: AppSizes.logoStatus);
    final colors = Theme.of(tester.element(cat)).colorScheme;

    expect(cat, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final texts = tester.widgetList<Text>(find.byType(Text)).toList();
    expect(texts, hasLength(1));
    expect(
      texts.single.textSpan?.toPlainText(),
      '${MovieListLoadingView.message}...',
    );
    expect(texts.single.style?.color, colors.onSurfaceVariant);
    expect(find.byType(PrimaryActionButton), findsNothing);
  });

  testWidgets('AC-10: the loading message is a live region, the cat hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(
      tester.getSemantics(find.textContaining(MovieListLoadingView.message)),
      isSemantics(label: MovieListLoadingView.message, isLiveRegion: true),
    );
    final cat = findLogo(LogoExpression.peeking);
    expect(_isExcludedFromSemantics(tester, cat), true);
    semantics.dispose();
  });
}
