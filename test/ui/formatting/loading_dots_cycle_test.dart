import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/text/loading_dots_cycle.dart';

void main() {
  test('#326 AC-1: three dots first, then 0, 1, 2, 3 and around again', () {
    expect(
      [for (var steps = 0; steps <= 8; steps++) steps]
          .map(LoadingDotsCycle.visibleAfter),
      [3, 0, 1, 2, 3, 0, 1, 2, 3],
    );
  });
}
