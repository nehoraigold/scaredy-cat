import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';

/// Every field by name, so a new field forces each test here to decide.
Map<String, bool> _fields(ScareVisibility visibility) => {
  'countdown': visibility.countdown,
  'intensity': visibility.intensity,
  'description': visibility.description,
  'count': visibility.count,
  'futureTimestamps': visibility.futureTimestamps,
};

void main() {
  final spoilerFree = ScareVisibilityPolicy.preset(isSpoilerFree: true);
  final notSpoilerFree = ScareVisibilityPolicy.preset(isSpoilerFree: false);

  test('AC-1: the spoiler-free preset shows only the next countdown and '
      'intensity while playing, and the list without counts in prep', () {
    expect(_fields(spoilerFree.playback), {
      'countdown': true,
      'intensity': true,
      'description': false,
      'count': false,
      'futureTimestamps': false,
    });
    expect(_fields(spoilerFree.prep), {
      'countdown': false,
      'intensity': true,
      'description': true,
      'count': false,
      'futureTimestamps': true,
    });
    expect(spoilerFree.prepListStartsExpanded, isFalse);
  });

  test('AC-2: the other preset differs only in the playback description', () {
    expect(_fields(notSpoilerFree.prep), _fields(spoilerFree.prep));
    expect(
      _fields(notSpoilerFree.playback),
      {..._fields(spoilerFree.playback), 'description': true},
    );
    expect(
      notSpoilerFree.prepListStartsExpanded,
      spoilerFree.prepListStartsExpanded,
    );
  });
}
