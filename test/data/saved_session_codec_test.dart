import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/saved_session_codec.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/warnings/due_jump_scare.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';

const _codec = SavedSessionCodec();
const _exact = Duration(minutes: 42, microseconds: 123457);

void _expectRoundTrip(SavedSession session) {
  final read = _codec.decode(_codec.encode(session));

  expect(read.movieId, session.movieId);
  expect(read.position, session.position);
  expect(read.savedAt.isAtSameMomentAs(session.savedAt), isTrue);
  expect(read.isPlaying, session.isPlaying);
  expect(read.warned.through, session.warned.through);
  expect(read.warned.byNotification, session.warned.byNotification);
}

/// A valid saved session with [changes] made to its JSON fields.
String _jsonWith(Map<String, Object?> changes) {
  final valid = jsonDecode(_codec.encode(buildSavedSession()));
  return jsonEncode({...valid as Map<String, Object?>, ...changes});
}

void main() {
  test('AC-26: a local time is read back as the same instant', () {
    _expectRoundTrip(
      buildSavedSession(savedAt: DateTime(2026, 12, 29, 21, 15, 30, 123, 456)),
    );
  });

  group('AC-27: every field survives exactly', () {
    test('while playing, with exact times and notification scares', () {
      _expectRoundTrip(
        buildSavedSession(
          position: _exact,
          savedAt: DateTime.utc(2026, 12, 29, 21, 15, 30, 123, 456),
          warned: WarnedScares.restored(
            through: _exact + seconds(3),
            byNotification: {_exact, seconds(300)},
          ),
        ),
      );
    });

    test('while paused at the very start, with nothing warned', () {
      expect(WarnedScares.none.through, DueJumpScare.beforeStart);
      _expectRoundTrip(
        buildSavedSession(isPlaying: false, position: Duration.zero),
      );
    });
  });

  group('AC-28: decode throws a FormatException for', () {
    final impossible = <String, String>{
      'text that is not JSON': 'not JSON',
      'a list': '[]',
      'a string': '"x"',
      'null': 'null',
      'an empty movie id': _jsonWith({'movieId': ''}),
      'a negative position': _jsonWith({'position': -1}),
      'a fractional position': _jsonWith({'position': 1.5}),
      'a warned time of −2 µs': _jsonWith({'warnedThrough': -2}),
      'a fractional warned time': _jsonWith({'warnedThrough': 1.5}),
      'a negative notification time': _jsonWith({
        'warnedByNotification': [1, -1],
      }),
      'a notification time that is not a whole number': _jsonWith({
        'warnedByNotification': [1.5],
      }),
      'a notification time that is text': _jsonWith({
        'warnedByNotification': ['1'],
      }),
      'a time that does not parse': _jsonWith({'savedAt': 'yesterday'}),
      'a time that is not UTC': _jsonWith({'savedAt': '2026-12-29T21:15:30'}),
    };
    impossible.forEach((name, text) {
      test(name, () {
        expect(() => _codec.decode(text), throwsFormatException);
      });
    });

    final valid = jsonDecode(_jsonWith({})) as Map<String, Object?>;
    for (final field in valid.keys) {
      test('a missing "$field"', () {
        final text = jsonEncode({...valid}..remove(field));
        expect(() => _codec.decode(text), throwsFormatException);
      });

      test('a mistyped "$field"', () {
        final text = _jsonWith({field: <String, Object?>{}});
        expect(() => _codec.decode(text), throwsFormatException);
      });
    }
  });
}
