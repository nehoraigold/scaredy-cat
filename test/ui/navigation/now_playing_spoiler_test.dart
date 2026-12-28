import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';

import '../../fakes/scare_at.dart';
import 'now_playing_harness.dart';

const _description = 'The ghost bursts out of the wardrobe';

final _movie = Movie(
  id: 'test-spoiler-test',
  title: 'Spoiler Test',
  jumpScares: [
    JumpScare(
      time: seconds(130),
      description: _description,
      type: JumpScareType.major,
    ),
    JumpScare(
      time: seconds(260),
      description: _description,
      type: JumpScareType.minor,
    ),
  ],
);

final _forbidden = RegExp(
  '$_description|major|minor|unknown|2:10|4:20|scares',
  caseSensitive: false,
);

void main() {
  testWidgets('AC-10: the bar never shows scare details or the count', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await playThenLeave(tester, movie: _movie);

    final barTexts = tester
        .widgetList<Text>(
          find.descendant(of: nowPlayingBar, matching: find.byType(Text)),
        )
        .map((text) => text.data!);
    final barLabel = tester.getSemantics(nowPlayingBar).label;

    expect(barTexts, isNotEmpty);
    for (final shown in [...barTexts, barLabel]) {
      expect(shown, isNot(contains(_forbidden)));
    }
    semantics.dispose();
  });
}
