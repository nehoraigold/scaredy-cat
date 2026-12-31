import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';

void main() {
  final mixed = JumpScareSchedule([
    scareOfTypeAt(seconds(30), JumpScareType.unknown),
    scareOfTypeAt(seconds(10), JumpScareType.minor),
    scareOfTypeAt(seconds(20), JumpScareType.major),
  ]);

  test('AC-6: All scares returns the same schedule instance', () {
    expect(ScareFilter.all.applyTo(mixed), same(mixed));
  });

  test('AC-6: Major only warns about major and unknown, not minor', () {
    bool warns(JumpScareType type) =>
        ScareFilter.majorOnly.warnsAbout(scareOfTypeAt(seconds(1), type));

    expect(warns(JumpScareType.major), isTrue);
    expect(warns(JumpScareType.unknown), isTrue);
    expect(warns(JumpScareType.minor), isFalse);
  });

  test('AC-6: All scares warns about every type', () {
    for (final type in JumpScareType.values) {
      expect(ScareFilter.all.warnsAbout(scareOfTypeAt(seconds(1), type)), true);
    }
  });

  test('AC-6: Major only drops the minor scares, keeping time order', () {
    final filtered = ScareFilter.majorOnly.applyTo(mixed);

    expect(filtered.inTimeOrder.map((scare) => scare.type), [
      JumpScareType.major,
      JumpScareType.unknown,
    ]);
  });

  test('All scares is the standard choice', () {
    expect(ScareFilter.standard, ScareFilter.all);
  });
}
