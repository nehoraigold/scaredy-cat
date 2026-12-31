import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'scare_warnings_rig.dart';

void main() {
  test('AC-14: a filter change notifies until the listener is removed', () {
    final rig = ScareWarningsRig([10]);
    var notified = 0;
    void listener() => notified++;
    rig.warnings.addListener(listener);

    rig.scareFilter.value = ScareFilter.majorOnly;
    rig.warnings.removeListener(listener);
    rig.scareFilter.value = ScareFilter.all;
    rig.leadTime.value = seconds(5);

    expect(notified, 1);
  });

  test('AC-14: a lead change and a filter change each notify', () {
    final rig = ScareWarningsRig([10]);
    var notified = 0;
    rig.warnings.addListener(() => notified++);

    rig.leadTime.value = seconds(3);
    rig.scareFilter.value = ScareFilter.majorOnly;

    expect(notified, 2);
  });

  test('AC-14: scareFilter reads the current value at each call', () {
    final rig = ScareWarningsRig([10]);
    expect(rig.warnings.scareFilter, ScareFilter.all);

    rig.scareFilter
      ..value = ScareFilter.majorOnly
      ..value = ScareFilter.all
      ..value = ScareFilter.majorOnly;

    expect(rig.warnings.scareFilter, ScareFilter.majorOnly);
  });
}
