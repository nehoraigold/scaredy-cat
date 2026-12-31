import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

/// "jump scare" or "jump scares" for [count] of them, and "major jump scares"
/// under [ScareFilter.majorOnly].
String scareNoun(int count, {ScareFilter scareFilter = ScareFilter.standard}) {
  final noun = count == 1 ? 'jump scare' : 'jump scares';
  return switch (scareFilter) {
    ScareFilter.all => noun,
    ScareFilter.majorOnly => 'major $noun',
  };
}
