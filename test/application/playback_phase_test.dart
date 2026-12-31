import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';

import '../fakes/scare_at.dart';

ScareCountdown _left(int value) =>
    ScareCountdown.until(seconds(value), elapsed: Duration.zero);

void main() {
  group('AC-11: PlaybackPhase.of', () {
    final cases = <String, (PlaybackStatus, ScareCountdown?, PlaybackPhase)>{
      'not started': (
        PlaybackStatus.notStarted,
        _left(42),
        PlaybackPhase.notStarted,
      ),
      'counting': (PlaybackStatus.playing, _left(42), PlaybackPhase.counting),
      'imminent': (PlaybackStatus.playing, _left(9), PlaybackPhase.imminent),
      '10 s is still counting': (
        PlaybackStatus.playing,
        _left(10),
        PlaybackPhase.counting,
      ),
      'no countdown while playing': (
        PlaybackStatus.playing,
        null,
        PlaybackPhase.noMoreWarnings,
      ),
      'paused': (PlaybackStatus.paused, _left(9), PlaybackPhase.paused),
      'paused with no scare left': (
        PlaybackStatus.paused,
        null,
        PlaybackPhase.paused,
      ),
      'finished': (PlaybackStatus.finished, _left(9), PlaybackPhase.finished),
      'finished with no scare left': (
        PlaybackStatus.finished,
        null,
        PlaybackPhase.finished,
      ),
      'not started with no scares': (
        PlaybackStatus.notStarted,
        null,
        PlaybackPhase.notStarted,
      ),
    };
    for (final MapEntry(key: name, value: (status, countdown, phase))
        in cases.entries) {
      test('AC-11: $name', () {
        expect(PlaybackPhase.of(status, countdown), phase);
      });
    }
  });
}
