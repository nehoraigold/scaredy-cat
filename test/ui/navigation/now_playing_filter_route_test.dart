import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_start.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../find_back_button.dart';
import '../record_platform_messages.dart';
import 'now_playing_harness.dart';

final _movie = buildMovie(
  title: 'Typed Movie',
  jumpScares: [scareOfTypeAt(seconds(130), JumpScareType.major)],
  runtime: seconds(5000),
);

Future<void> _choose(WidgetTester tester, ScareFilter filter) async {
  final preference = tester
      .element(find.byType(MaterialApp))
      .read<ScareFilterPreference>();
  await preference.chooseFilter(filter);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-19: a filter change is announced by the bar only on the '
      'shell, not while the movie screen covers it', (tester) async {
    final announced = recordAnnouncements(tester);
    await playThenLeave(tester, movie: _movie);
    expect(announced, [SessionStart.announcement]);
    announced.clear();

    await _choose(tester, ScareFilter.majorOnly);
    expect(announced, [PlaybackPhaseLabel.nextMajor]);

    await tapBar(tester);
    await _choose(tester, ScareFilter.all);
    expect(find.text(PlaybackPhaseLabel.next), findsOneWidget);
    expect(announced, [PlaybackPhaseLabel.nextMajor]);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    await _choose(tester, ScareFilter.majorOnly);
    expect(announced, [
      PlaybackPhaseLabel.nextMajor,
      PlaybackPhaseLabel.nextMajor,
    ]);
  });
}
