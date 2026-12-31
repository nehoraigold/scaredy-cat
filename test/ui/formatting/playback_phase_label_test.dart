import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

List<String> _labels(ScareFilter scareFilter) => [
  for (final phase in PlaybackPhase.values)
    PlaybackPhaseLabel.of(phase, scareFilter: scareFilter),
];

void main() {
  test('AC-11, AC-30 (#72), AC-33 (#72): each phase has its label; the '
      'countdown runs to the next scare', () {
    expect(_labels(ScareFilter.all), [
      'Next scare in',
      'Next scare in',
      'Jump scare now',
      'No more warnings',
      'Paused',
      'The movie is over',
    ]);
  });

  test('AC-17: under Major only the countdown label says major, and the '
      'other labels are the same', () {
    expect(_labels(ScareFilter.majorOnly), [
      'Next major scare in',
      'Next major scare in',
      'Jump scare now',
      'No more warnings',
      'Paused',
      'The movie is over',
    ]);
  });

  test('AC-17: the countdown in words says major only under Major only', () {
    const left = Duration(seconds: 42);

    expect(
      PlaybackPhaseLabel.countdown(left, scareFilter: ScareFilter.all),
      '42 seconds to the next scare',
    );
    expect(
      PlaybackPhaseLabel.countdown(left, scareFilter: ScareFilter.majorOnly),
      '42 seconds to the next major scare',
    );
  });

  test('AC-17: no label gives away how many scares were skipped', () {
    final labels = [
      ..._labels(ScareFilter.majorOnly),
      PlaybackPhaseLabel.countdown(
        const Duration(seconds: 42),
        scareFilter: ScareFilter.majorOnly,
      ),
    ];

    for (final label in labels) {
      expect(label, isNot(contains('minor')));
      expect(label, isNot(contains('skip')));
    }
  });
}
