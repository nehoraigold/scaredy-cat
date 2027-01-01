import '../navigation/tab_edge_pull_harness.dart';
import 'golden_test_case.dart';

void main() {
  for (final (id, end) in [
    ('AC-25', TabEnd.movies),
    ('AC-26', TabEnd.settings),
  ]) {
    testGolden(
      '$id: ${end.tab} held 200 dp past its end',
      goldenFile: 'goldens/tab_pull_${end.name}.png',
      pumpState: (tester) async {
        await pumpAtEnd(tester, end);
        await holdPull(tester, end);
      },
    );
  }
}
