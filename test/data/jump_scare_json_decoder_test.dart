import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/jump_scare_json_decoder.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

void main() {
  test('parses time, description and major type', () {
    final scare = JumpScareJsonDecoder.decode({
      'time': '0:12:34',
      'description': 'Door slams',
      'type': 'major',
    });

    expect(scare.time, const Duration(minutes: 12, seconds: 34));
    expect(scare.description, 'Door slams');
    expect(scare.type, JumpScareType.major);
  });

  test('parses minor type', () {
    final scare = JumpScareJsonDecoder.decode({
      'time': '0:00:01',
      'type': 'minor',
    });

    expect(scare.type, JumpScareType.minor);
  });

  test('defaults to unknown type and empty description', () {
    final scare = JumpScareJsonDecoder.decode({
      'time': '0:00:01',
      'type': 'huge',
    });

    expect(scare.type, JumpScareType.unknown);
    expect(scare.description, '');
  });

  test('E-4: accepts the zero and late time boundaries', () {
    expect(
      JumpScareJsonDecoder.decode({'time': '0:00:00'}).time,
      Duration.zero,
    );
    expect(
      JumpScareJsonDecoder.decode({'time': '2:59:59'}).time,
      const Duration(hours: 2, minutes: 59, seconds: 59),
    );
  });

  test('throws only FormatException on malformed input', () {
    const malformed = <Object?>[
      {'time': '1:xx:03'},
      {'time': '-1:00:00'},
      {'time': 5},
      {'description': 'no time'},
      {'time': '0:00:01', 'description': 3},
      'not an object',
    ];
    for (final json in malformed) {
      expect(
        () => JumpScareJsonDecoder.decode(json),
        throwsFormatException,
        reason: '$json',
      );
    }
  });
}
