import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/playback/time_move_labels.dart';

import '../../fakes/scare_at.dart';

void main() {
  for (final (offset, label) in [
    (-5, 'Back 5 seconds'),
    (5, 'Forward 5 seconds'),
    (-15, 'Back 15 seconds'),
    (30, 'Forward 30 seconds'),
  ]) {
    test('#505 AC-17: a move by $offset s is "$label"', () {
      expect(TimeMoveLabels.by(seconds(offset)), label);
    });
  }

  test('#505 AC-17: a move to a time says only the time', () {
    expect(
      TimeMoveLabels.to(const Duration(minutes: 12, seconds: 5)),
      'Moved to 0:12:05',
    );
  });
}
