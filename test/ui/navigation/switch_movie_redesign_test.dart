import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../watch_movie.dart';
import 'now_playing_harness.dart';
import 'switch_movie_harness.dart';

void main() {
  testWidgets('AC-28: the restyled sheet keeps its heading, body and both '
      'buttons, in order', (tester) async {
    await openSheetOverOther(tester);

    final texts = tester
        .widgetList<Text>(
          find.descendant(of: switchSheet, matching: find.byType(Text)),
        )
        .map((text) => text.data);
    expect(texts, [
      SwitchMovieSheet.heading,
      SwitchMovieSheet.body(nowPlayingMovie.title),
      SwitchMovieSheet.keepLabel,
      SwitchMovieSheet.switchLabel,
    ]);
  });

  testWidgets('AC-29: Keep closes the sheet and the timer keeps running', (
    tester,
  ) async {
    await openSheetOverOther(tester);

    await chooseOnSwitchSheet(tester, label: SwitchMovieSheet.keepLabel);

    expect(switchSheet, findsNothing);
    expect(readyScreen, findsNothing);
    expect(selectionOf(tester).value, same(nowPlayingMovie));
    expect(playbackOf(tester).status, PlaybackStatus.playing);
  });

  testWidgets('AC-29: Stop and watch this one opens Ready for the new '
      'movie', (tester) async {
    await openSheetOverOther(tester);

    await chooseOnSwitchSheet(tester);

    expect(switchSheet, findsNothing);
    expect(tester.widget<ReadyScreen>(readyScreen).movie, same(otherMovie));
  });
}
