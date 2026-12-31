import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

/// Which jump scares warn. An unknown type always warns, because skipping a
/// scare that might be major would break the app's one promise.
enum ScareFilter {
  all,
  majorOnly;

  static const standard = all;

  bool warnsAbout(JumpScare scare) => switch (this) {
    all => true,
    majorOnly => scare.type != JumpScareType.minor,
  };

  /// The scares in [schedule] that warn. [all] returns [schedule] itself.
  JumpScareSchedule applyTo(JumpScareSchedule schedule) => switch (this) {
    all => schedule,
    majorOnly => schedule.where(warnsAbout),
  };
}
