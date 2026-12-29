import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/movie_payloads.dart';
import '../ui/watch_movie.dart';
import 'startup_harness.dart';

const _haunting = 'The Haunting';

/// The bundled Haunting's first scare, from [MoviePayloads.twoMoviesJson].
const _firstScare = Duration(minutes: 10);

/// Records each plain vibration, the one a jump scare warning makes. A tap's
/// light haptic goes through the same method with an argument.
List<MethodCall> _recordVibrations(WidgetTester tester) {
  final vibrations = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate' && call.arguments == null) {
        vibrations.add(call);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return vibrations;
}

Future<void> _openAndWatch(WidgetTester tester) async {
  await tester.tap(find.text(_haunting));
  await tester.pumpAndSettle();
  await watchMovie(tester);
}

void main() {
  testWidgets('AC-13: watching a movie up to a scare reaches every '
      'collaborator and vibrates', (tester) async {
    final app = StartupHarness(bundledMovies: MoviePayloads.twoMovies);
    final vibrations = _recordVibrations(tester);
    await app.start(tester);

    await _openAndWatch(tester);
    final beforeScare = vibrations.length;
    app.clock.tickAt(_firstScare);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(app.clock.isRunning, isTrue);
    expect(vibrations.length, greaterThan(beforeScare));
  });

  testWidgets('AC-12: a new app built after the first is removed starts '
      'cleanly with its own clock', (tester) async {
    final app = StartupHarness(bundledMovies: MoviePayloads.twoMovies);
    await app.start(tester);
    await _openAndWatch(tester);

    await tester.pumpWidget(const SizedBox());
    await app.start(tester);
    await _openAndWatch(tester);

    expect(tester.takeException(), isNull);
    expect(app.createdClocks, hasLength(2));
    expect(app.createdClocks.first.isDisposed, isTrue);
    expect(app.clock.isDisposed, isFalse);
    expect(app.clock.isRunning, isTrue);
  });
}
