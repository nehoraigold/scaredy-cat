import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_visibilities.dart';
import '../../fakes/three_scare_movie.dart';
import '../expand_scare_list.dart';
import 'policy_movie_harness.dart';

final _spoilerFree = ScareVisibilityPolicy.preset(isSpoilerFree: true);

ScareVisibilityPolicy _withPlayback(ScareVisibility playback) =>
    ScareVisibilityPolicy(
      prep: _spoilerFree.prep,
      playback: playback,
      prepListStartsExpanded: _spoilerFree.prepListStartsExpanded,
    );

Future<void> _playAtStart(
  WidgetTester tester,
  ScareVisibilityPolicy policy,
) async {
  final app = PolicyMovieHarness(threeScareMovie, policy);
  await app.pump(tester);
  await app.startAt(tester, Duration.zero);
}

/// What the timer shows of the next scare, by field.
Map<String, bool> _shown() => {
  'label': _isShown(PlaybackPhaseLabel.next.toUpperCase()),
  'countdown': _isShown('00:30'),
  'intensity': _isShown('Minor scare'),
  'description': _isShown('Door slams'),
};

bool _isShown(String text) => find.text(text).evaluate().isNotEmpty;

void main() {
  final base = _spoilerFree.playback;
  final flips = {
    'countdown': visibilityWith(base, countdown: false),
    'intensity': visibilityWith(base, intensity: false),
    'description': visibilityWith(base, description: true),
  };
  const baseShown = {
    'label': true,
    'countdown': true,
    'intensity': true,
    'description': false,
  };

  testWidgets('AC-42: the spoiler-free preset shows its base fields', (
    tester,
  ) async {
    await _playAtStart(tester, _spoilerFree);

    expect(_shown(), baseShown);
  });

  for (final MapEntry(key: field, value: playback) in flips.entries) {
    testWidgets('AC-42: flipping only $field changes only $field', (
      tester,
    ) async {
      await _playAtStart(tester, _withPlayback(playback));

      expect(_shown(), {...baseShown, field: !baseShown[field]!});
    });
  }

  testWidgets('AC-42: prep futureTimestamps false hides the list', (
    tester,
  ) async {
    final app = PolicyMovieHarness(
      threeScareMovie,
      ScareVisibilityPolicy(
        prep: visibilityWith(_spoilerFree.prep, futureTimestamps: false),
        playback: _spoilerFree.playback,
        prepListStartsExpanded: false,
      ),
    );

    await app.pump(tester);

    expect(scareListHeader, findsNothing);
  });

  testWidgets('AC-42: prepListStartsExpanded true starts it expanded', (
    tester,
  ) async {
    final app = PolicyMovieHarness(
      threeScareMovie,
      ScareVisibilityPolicy(
        prep: _spoilerFree.prep,
        playback: _spoilerFree.playback,
        prepListStartsExpanded: true,
      ),
    );

    await app.pump(tester);

    expect(find.byType(JumpScareTile), findsNWidgets(3));
  });
}
