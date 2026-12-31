import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/stored_movie_payload_codec.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

void main() {
  const codec = StoredMoviePayloadCodec();
  final savedAt = DateTime.utc(2026, 12, 29, 21, 15, 30, 123);

  Uint8List header(String text) => Uint8List.fromList(utf8.encode(text));

  test('EC-6: any bytes and a UTC time survive a round trip exactly', () {
    final payloads = <String, List<int>>{
      'empty': const [],
      'JSON': utf8.encode('{"movies": []}'),
      'newlines': utf8.encode('a\nb\n\n'),
      'not UTF-8': const [0xFF, 0xFE, 0x0A, 0x00, 0x80],
    };
    payloads.forEach((name, bytes) {
      final decoded = codec.decode(
        codec.encode(
          StoredMoviePayload(
            bytes: Uint8List.fromList(bytes),
            apiVersion: 'v1',
            savedAt: savedAt,
          ),
        ),
      );

      expect(decoded.bytes, bytes, reason: name);
      expect(decoded.apiVersion, 'v1', reason: name);
      expect(decoded.savedAt, savedAt, reason: name);
      expect(decoded.savedAt.isUtc, isTrue, reason: name);
    });
  });

  test('EC-6: a local time is saved as the same instant in UTC', () {
    final local = DateTime(2026, 12, 29, 21);
    final decoded = codec.decode(
      codec.encode(
        StoredMoviePayload(
          bytes: Uint8List(0),
          apiVersion: 'v1',
          savedAt: local,
        ),
      ),
    );

    expect(decoded.savedAt, local.toUtc());
  });

  test('E-3: an entity tag survives a round trip, and null stays null', () {
    for (final tag in [null, '"v1"', 'W/"weak"', '"a:b"', '"q"uote"']) {
      final decoded = codec.decode(
        codec.encode(
          StoredMoviePayload(
            bytes: Uint8List.fromList(utf8.encode('{}')),
            apiVersion: 'v1',
            savedAt: savedAt,
            entityTag: tag,
          ),
        ),
      );

      expect(decoded.entityTag, tag, reason: '$tag');
      expect(decoded.savedAt, savedAt, reason: '$tag');
      expect(decoded.bytes, utf8.encode('{}'), reason: '$tag');
    }
  });

  test('E-3, E-4: a two-field header from the previous build decodes with '
      'no entity tag', () {
    final decoded = codec.decode(header('v1 2026-12-29T21:00:00.000Z\n{}'));

    expect(decoded.apiVersion, 'v1');
    expect(decoded.entityTag, isNull);
    expect(decoded.bytes, utf8.encode('{}'));
  });

  test('EC-6, E-3: a header with the wrong shape throws FormatException', () {
    final malformed = <String, Uint8List>{
      'empty file': Uint8List(0),
      'no header line': header('v1 2026-12-29T21:00:00.000Z'),
      'no time': header('v1\n{}'),
      'empty version': header(' 2026-12-29T21:00:00.000Z\n{}'),
      'four fields': header('v1 2026-12-29T21:00:00.000Z "a" x\n{}'),
      'empty tag': header('v1 2026-12-29T21:00:00.000Z \n{}'),
      'empty header': header('\n{}'),
      'bad time': header('v1 yesterday\n{}'),
      'time not UTC': header('v1 2026-12-29T21:00:00.000\n{}'),
      'header not UTF-8': Uint8List.fromList([0xFF, 0x0A]),
    };
    malformed.forEach((name, stored) {
      expect(() => codec.decode(stored), throwsFormatException, reason: name);
    });
  });
}
