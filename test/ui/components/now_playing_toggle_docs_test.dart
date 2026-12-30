import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _nowPlayingEntry() {
  final lines = File('docs/design/screens/navigation.md').readAsLinesSync();
  final start = lines.indexWhere(
    (line) => line.startsWith('- **Now-playing bar**'),
  );
  final rest = lines.skip(start + 1).takeWhile((line) => line.startsWith('  '));
  return [lines[start], ...rest].join('\n');
}

void main() {
  test('AC-10: the design docs describe the toggle ring and its two nodes', () {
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
