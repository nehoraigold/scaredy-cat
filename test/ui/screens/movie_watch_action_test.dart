import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_watch_action.dart';

import '../components/component_harness.dart';

void main() {
  testWidgets('E-7: renders alone with Watch Movie over its hint, and calls '
      'onWatch once per tap', (tester) async {
    var watched = 0;
    await pumpComponent(
      tester,
      SizedBox(
        width: phoneWidth,
        child: MovieWatchAction(onWatch: () => watched++),
      ),
    );

    final button = find.byType(PrimaryActionButton);
    final hint = find.text(MovieWatchAction.watchHint);
    expect(find.text(MovieWatchAction.watchLabel), findsOneWidget);
    expect(
      tester.getTopLeft(hint).dy,
      greaterThan(tester.getBottomLeft(button).dy),
    );

    await tester.tap(button);
    expect(watched, 1);
    await tester.tap(button);
    expect(watched, 2);
  });

  test('the Movie screen keeps its aliases for the copy', () {
    expect(MovieScreen.watchLabel, MovieWatchAction.watchLabel);
    expect(MovieScreen.watchHint, MovieWatchAction.watchHint);
  });
}
