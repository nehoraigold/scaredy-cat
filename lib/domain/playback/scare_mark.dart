import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

/// Where one jump scare falls on the timer's progress ring, and its type.
final class ScareMark {
  const ScareMark({required this.position, required this.type});

  /// 0 at the start of the ring, 1 at its end.
  final double position;
  final JumpScareType type;

  @override
  bool operator ==(Object other) =>
      other is ScareMark && other.position == position && other.type == type;

  @override
  int get hashCode => Object.hash(position, type);
}
