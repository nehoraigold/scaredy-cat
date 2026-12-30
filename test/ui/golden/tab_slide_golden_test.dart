import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../navigation/tab_slide_harness.dart';
import 'golden_test_case.dart';

void main() {
  testGolden(
    'AC-13: a tap on Settings caught mid-slide',
    goldenFile: 'goldens/tab_slide_mid.png',
    pumpState: (tester) async {
      await AppHarness(SampleMovies.two).pump(tester);
      await tester.pumpAndSettle();
      await slideFor(tester, 'Settings', ms(60));
    },
  );
}
