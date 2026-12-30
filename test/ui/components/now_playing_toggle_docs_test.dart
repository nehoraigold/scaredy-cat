import 'package:flutter_test/flutter_test.dart';

import '../../tooling/design_docs.dart';

void main() {
  test('AC-10: the design docs describe the toggle ring and its two nodes', () {
    final entry = designDocEntry(
      'docs/design/screens/navigation.md',
      '**Now-playing bar**',
    );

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
