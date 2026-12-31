import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/scare_at.dart';
import 'app_harness.dart';
import 'find_back_button.dart';
import 'watch_movie.dart';

const _watchMovie = 'Watch Movie';
const _start = 'Elapsed 0:00:00';

final _movieA = movieWithScaresAt('Movie A', [seconds(5)]);
final _movieB = movieWithScaresAt('Movie B', [seconds(8)]);

Future<AppHarness> _openMovie(WidgetTester tester, String title) async {
  final app = AppHarness([_movieA, _movieB]);
  await app.pump(tester);
  await app.openMovie(tester, title);
  return app;
}

Future<void> _watch(WidgetTester tester) => watchMovie(tester);

void main() {
  testWidgets('AC-34: tapping a movie opens it ready to watch', (tester) async {
    await _openMovie(tester, _movieA.title);

    expect(find.text(_watchMovie), findsOneWidget);
    expect(find.byType(ScareCountdownHero), findsNothing);
  });

  testWidgets('AC-35: watching shows playback, and its toggle pauses/resumes', (
    tester,
  ) async {
    final app = await _openMovie(tester, _movieA.title);
    await _watch(tester);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(find.text(_start), findsOneWidget);
    expect(app.clock.isRunning, isTrue);

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();
    expect(app.clock.isRunning, isFalse);

    await tester.tap(find.byTooltip(PlaybackControl.playLabel));
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-36: passing a scare warns once', (tester) async {
    final app = await _openMovie(tester, _movieA.title);
    await _watch(tester);

    app.clock
      ..tickAt(seconds(4))
      ..tickAt(seconds(6));
    await tester.pump();

    expect(app.alert.warned, [_movieA.jumpScares.single]);
    expect(find.text('Elapsed 0:00:06'), findsOneWidget);
  });

  testWidgets('AC-37: another movie starts fresh after Back and a confirm', (
    tester,
  ) async {
    final app = await _openMovie(tester, _movieA.title);
    await _watch(tester);
    app.clock.tickAt(seconds(7));
    await tester.pump();

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    await app.openMovie(tester, _movieB.title);

    expect(find.text(_watchMovie), findsOneWidget);
    expect(find.textContaining('0:00:07'), findsNothing);
    await openSwitchSheet(tester);
    await chooseOnSwitchSheet(tester);
    await tester.tap(find.text(ReadyScreen.startLabel));
    await tester.pumpAndSettle();
    expect(find.text(_start), findsOneWidget);
  });
}
