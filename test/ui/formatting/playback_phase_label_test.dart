import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

void main() {
  test('AC-11, AC-30 (#72), AC-33 (#72): each phase has its label; the '
      'countdown runs to the next scare', () {
    expect(PlaybackPhase.values.map(PlaybackPhaseLabel.of), [
      'Next scare in',
      'Next scare in',
      'Jump scare now',
      'No more warnings',
      'Paused',
      'The movie is over',
    ]);
  });
}
