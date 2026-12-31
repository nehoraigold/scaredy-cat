import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/scare_level.dart';

void main() {
  const levels = {
    1: ScareLevel.tame,
    5: ScareLevel.tame,
    6: ScareLevel.moderate,
    14: ScareLevel.moderate,
    15: ScareLevel.relentless,
    40: ScareLevel.relentless,
  };
  for (final MapEntry(key: count, value: level) in levels.entries) {
    test('#422 AC-2: $count scares is ${level.name}', () {
      expect(ScareLevel.of(count), level);
    });
  }
}
