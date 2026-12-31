import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';

import '../../fakes/fake_movie_reader.dart';
import '../main_screen_harness.dart';

const _failures = <MovieLoadFailure>[
  MovieNetworkFailure(),
  MovieServerFailure(503),
  MovieDataFailure(),
];

Iterable<String> _shownLines(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(MovieLoadErrorView),
        matching: find.byType(Text),
      ),
    )
    .map((text) => text.data!)
    .where((line) => line != MovieLoadErrorView.retryLabel);

void main() {
  testWidgets('AC-29: each failure shows its own plain-language message', (
    tester,
  ) async {
    final messages = <String>[];
    for (final failure in _failures) {
      await tester.pumpWidget(
        MainScreenHarness(FakeMovieReader.failing(failure)),
      );
      // #229: the loading view fades out.
      await tester.pumpAndSettle();
      messages.add(_shownLines(tester).join(' '));

      expect(find.text('Loading movies...'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }

    expect(messages.toSet(), hasLength(_failures.length));
    expect(messages.where((message) => message.contains('503')), hasLength(1));
    for (final message in messages) {
      expect(message, isNot(contains('Instance of')));
      expect(message, isNot(contains('Failure')));
    }
  });

  testWidgets('AC-32: fits at text scale 2.0 and exposes its message', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final failure in _failures) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 480),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(body: MovieLoadErrorView(failure, onRetry: () {})),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final message = _shownLines(tester).join('\n');
      expect(find.bySemanticsLabel(message), findsOneWidget);
    }
    semantics.dispose();
  });
}
