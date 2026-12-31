import 'package:scaredy_cat/data/movies/clock_time.dart';
import 'package:scaredy_cat/data/movies/json_field.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

abstract final class JumpScareJsonDecoder {
  static JumpScare decode(Object? json) => switch (json) {
    final Map<String, Object?> fields && {'time': final String time} =>
      JumpScare(
        time: ClockTime.parse(time),
        description: JsonField.optionalString(fields, 'description') ?? '',
        type: _parseType(fields['type']),
      ),
    _ => throw const FormatException(
      'A jump scare must be an object with a string "time"',
    ),
  };

  static JumpScareType _parseType(Object? type) => switch (type) {
    'major' => JumpScareType.major,
    'minor' => JumpScareType.minor,
    _ => JumpScareType.unknown,
  };
}
