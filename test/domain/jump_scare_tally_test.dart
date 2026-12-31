import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

List<JumpScare> _scares(JumpScareType type, int count) => [
  for (var index = 0; index < count; index++)
    JumpScare(
      time: Duration(seconds: index),
      description: '$type $index',
      type: type,
    ),
];

void main() {
  test('#104 AC-1: counts major and minor scares and the total', () {
    final tally = JumpScareTally([
      ..._scares(JumpScareType.major, 2),
      ..._scares(JumpScareType.minor, 3),
    ]);

    expect(tally.total, 5);
    expect(tally.major, 2);
    expect(tally.minor, 3);
    expect(tally.isEmpty, isFalse);
  });

  test('#104 AC-2: unknown scares count only toward the total', () {
    final tally = JumpScareTally([
      ..._scares(JumpScareType.major, 1),
      ..._scares(JumpScareType.minor, 1),
      ..._scares(JumpScareType.unknown, 2),
    ]);

    expect(tally.total, 4);
    expect(tally.major, 1);
    expect(tally.minor, 1);
  });

  test('#104 AC-3: no scares is an empty tally', () {
    final tally = JumpScareTally(const []);

    expect(tally.total, 0);
    expect(tally.major, 0);
    expect(tally.minor, 0);
    expect(tally.isEmpty, isTrue);
  });

  test('#104 AC-4: only unknown scares is not empty', () {
    final tally = JumpScareTally(_scares(JumpScareType.unknown, 3));

    expect(tally.total, 3);
    expect(tally.major, 0);
    expect(tally.minor, 0);
    expect(tally.isEmpty, isFalse);
  });

  test('counts a one-pass iterable correctly', () {
    final tally = JumpScareTally(
      _scares(JumpScareType.major, 2).where((_) => true),
    );

    expect(tally.total, 2);
    expect(tally.major, 2);
  });
}
