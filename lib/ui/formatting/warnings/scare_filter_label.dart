import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

/// The words for a [ScareFilter].
abstract final class ScareFilterLabel {
  static const all = 'All scares';
  static const majorOnly = 'Major only';

  /// The selector's option.
  static String option(ScareFilter filter) => switch (filter) {
    ScareFilter.all => all,
    ScareFilter.majorOnly => majorOnly,
  };
}
