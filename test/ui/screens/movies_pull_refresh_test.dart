import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/sample_movies.dart';
import '../pull_to_refresh_driver.dart';
import '../record_platform_messages.dart';

final _quiet = SampleMovies.quietFilm.title;

void main() {
  testWidgets('AC-2: a pull past the trigger shows the new list and slides '
      'back', (tester) async {
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();
    expect(find.text(_quiet), findsNothing);

    await PullToRefreshDriver.pullAndRelease(tester);
    expect(find.text(_quiet), findsOneWidget);

    await PullToRefreshDriver.finishRefresh(tester);
    expect(PullToRefreshDriver.holdExtent(tester), 0);
  });

  testWidgets('AC-4: a pull released before the trigger downloads nothing', (
    tester,
  ) async {
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();

    await PullToRefreshDriver.pullAndRelease(tester, distance: 60);
    await tester.pumpAndSettle();

    expect(app.reader.callCount, 1);
    expect(find.text(_quiet), findsNothing);
    expect(PullToRefreshDriver.holdExtent(tester), 0);
  });

  testWidgets('AC-6: the list is held for at least a second, then slides '
      'back', (tester) async {
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();

    await PullToRefreshDriver.pullAndRelease(tester);
    expect(PullToRefreshDriver.holdExtent(tester), AppSizes.refreshHold);

    await tester.pump(const Duration(milliseconds: 900));
    expect(PullToRefreshDriver.holdExtent(tester), AppSizes.refreshHold);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(PullToRefreshDriver.holdExtent(tester), 0);
  });

  testWidgets('AC-8: a full pull never vibrates or plays a sound', (
    tester,
  ) async {
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();
    final calls = recordPlatformCalls(tester);

    await PullToRefreshDriver.pullAndRelease(tester);
    await PullToRefreshDriver.finishRefresh(tester);

    expect(
      calls.where(
        (call) =>
            call.startsWith('HapticFeedback') || call.startsWith('SystemSound'),
      ),
      isEmpty,
    );
    expect(app.hapticDevice.vibrations, 0);
    expect(app.tapFeedback.tapCount, 0);
  });

  testWidgets('AC-12: pulling again right after the slide back downloads '
      'once per release', (tester) async {
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();

    await PullToRefreshDriver.pullAndRelease(tester);
    await PullToRefreshDriver.finishRefresh(tester);
    await PullToRefreshDriver.pullAndRelease(tester);
    await PullToRefreshDriver.finishRefresh(tester);

    expect(app.reader.callCount, 3);
    expect(PullToRefreshDriver.holdExtent(tester), 0);
    expect(tester.takeException(), isNull);
  });
}
