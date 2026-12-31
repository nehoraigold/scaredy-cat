import 'package:scaredy_cat/domain/jump_scares/scare_level.dart';

/// The words for a [ScareLevel].
abstract final class ScareLevelLabel {
  static String of(ScareLevel level) => switch (level) {
    ScareLevel.tame => 'Tame',
    ScareLevel.moderate => 'Moderate',
    ScareLevel.relentless => 'Relentless',
  };
}
