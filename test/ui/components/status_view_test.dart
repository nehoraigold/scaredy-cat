import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';

import '../large_text_phone.dart';
import 'component_harness.dart';

const _leadingKey = Key('leading');
const _actionKey = Key('action');
const _leading = SizedBox(key: _leadingKey, width: 10, height: 10);
const _action = SizedBox(key: _actionKey, height: 10);
final _longDetail = List.filled(40, 'The movie server is very far.').join(' ');

void main() {
  testWidgets('AC-27: leading and detail alone render no title or action', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const StatusView(leading: _leading, detail: 'Detail'),
    );

    expect(find.byType(Text), findsOneWidget);
    expect(find.text('Detail'), findsOneWidget);
    expect(find.byKey(_actionKey), findsNothing);
  });

  testWidgets('with no leading, the title sits at the top of the message', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const StatusView(title: 'Title', detail: 'Detail'),
    );

    expect(
      find.descendant(
        of: find.byType(StatusView),
        matching: find.byType(ExcludeSemantics),
      ),
      findsNothing,
    );
    expect(
      tester.getTopLeft(find.text('Title')).dy,
      lessThan(tester.getTopLeft(find.text('Detail')).dy),
    );
  });

  testWidgets('AC-27: all four render as leading, title, detail, action', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const StatusView(
        leading: _leading,
        title: 'Title',
        detail: 'Detail',
        action: _action,
      ),
    );
    double topOf(Finder finder) => tester.getTopLeft(finder).dy;

    final tops = [
      topOf(find.byKey(_leadingKey)),
      topOf(find.text('Title')),
      topOf(find.text('Detail')),
      topOf(find.byKey(_actionKey)),
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(tops.toSet(), hasLength(4));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('AC-26: a very long detail wraps at text scale $scale', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        StatusView(leading: _leading, title: 'Title', detail: _longDetail),
        textScale: scale,
      );

      expect(tester.takeException(), isNull);
      expect(find.text(_longDetail), findsOneWidget);
    });
  }

  testWidgets('AC-23: at 2x a server error scrolls Try again into reach', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MovieLoadErrorView(
            const MovieServerFailure(503),
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final retry = find.text(MovieLoadErrorView.retryLabel);
    await tester.ensureVisible(retry);
    await tester.pump();
    expect(tester.getRect(retry).bottom, lessThanOrEqualTo(640));
  });
}
