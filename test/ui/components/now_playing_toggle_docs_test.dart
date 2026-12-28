import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _nowPlayingEntry() =>
    File('docs/DESIGN.md')
        .readAsLinesSync()
        .firstWhere((line) => line.startsWith('- **Now-playing bar**'));

void main() {
  test('AC-10: DESIGN.md describes the toggle ring and its two nodes', () {
    final entry = _nowPlayingEntry();

    for (final text in [
      'NowPlayingToggle',
      'nowPlayingToggle',
      'nowPlayingToggleIcon',
      'toggles playback in place',
      'frozen in white while paused',
      'The rest of the card',
      'two nodes',
      'Pause movie',
      'Resume movie',
    ]) {
      expect(entry, contains(text), reason: text);
    }
    expect(entry, isNot(contains('a pause icon')));
    expect(entry, isNot(contains('one tap target')));
    expect(entry, isNot(contains('nothing while paused')));
  });
}
