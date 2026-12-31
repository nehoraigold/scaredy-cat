import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import 'fake_playback_status_source.dart';

void main() {
  late FakePlaybackStatusSource playback;
  late List<PlaybackStatus> heard;

  void record() => heard.add(playback.status);

  setUp(() {
    playback = FakePlaybackStatusSource();
    heard = [];
  });

  test('AC-4: starts not started and unlistened', () {
    expect(playback.status, PlaybackStatus.notStarted);
    expect(playback.isListenedTo, isFalse);
  });

  test('AC-5: each helper sets the status and notifies once', () {
    playback.addListener(record);

    playback
      ..play()
      ..pause()
      ..finish()
      ..reset();

    expect(heard, [
      PlaybackStatus.playing,
      PlaybackStatus.paused,
      PlaybackStatus.finished,
      PlaybackStatus.notStarted,
    ]);
  });

  test('AC-6: tick notifies and leaves the status unchanged', () {
    playback
      ..play()
      ..addListener(record);

    playback.tick();

    expect(heard, [PlaybackStatus.playing]);
  });

  test('AC-7: isListenedTo follows add and remove', () {
    playback.addListener(record);
    expect(playback.isListenedTo, isTrue);

    playback.removeListener(record);
    expect(playback.isListenedTo, isFalse);
  });
}
