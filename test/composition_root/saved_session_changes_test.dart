import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';
import 'saved_session_app.dart';

const _back = -15;
const _forward = 15;

void main() {
  testWidgets('AC-1: Start saves the movie, playing from zero', (tester) async {
    final app = await SavedSessionApp.watching(tester);

    final saved = await app.saved();
    expect(saved?.movieId, sessionMovie.id);
    expect(saved?.position, Duration.zero);
    expect(saved?.savedAt, app.now);
    expect(saved?.isPlaying, isTrue);
    expect(saved?.warned.through, WarnedScares.none.through);
    expect(saved?.warned.byNotification, isEmpty);
  });

  testWidgets('AC-2: pause and resume save the exact position', (tester) async {
    const pausedAt = Duration(seconds: 42, milliseconds: 500);
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, pausedAt);

    await app.tapPlayPause(tester);

    final paused = await app.saved();
    expect(paused?.isPlaying, isFalse);
    expect(paused?.position, pausedAt);

    app.harness.wallClock.advance(const Duration(minutes: 10));
    await app.tapPlayPause(tester);

    final resumed = await app.saved();
    expect(resumed?.isPlaying, isTrue);
    expect(resumed?.position, pausedAt);
    expect(resumed?.savedAt, app.now);
  });

  testWidgets('AC-3: each move while playing is saved', (tester) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(60));

    for (final (offset, position) in [(_forward, 75), (_back, 60)]) {
      await app.adjust(tester, offset);

      final saved = (await app.saved())!;
      expect(saved.position, seconds(position), reason: '$offset s');
      expect(saved.isPlaying, isTrue, reason: '$offset s');
    }

    await app.playTo(tester, seconds(80));
    final saved = (await app.saved())!;
    expect(
      saved.position + app.now.difference(saved.savedAt),
      app.harness.clock.elapsed,
    );
  });

  testWidgets('AC-3: each move while paused is saved', (tester) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(60));
    await app.tapPlayPause(tester);

    for (final (offset, position) in [(_forward, 75), (_back, 60)]) {
      await app.adjust(tester, offset);

      final saved = await app.saved();
      expect(saved?.position, seconds(position), reason: '$offset s');
      expect(saved?.isPlaying, isFalse, reason: '$offset s');
    }
  });

  testWidgets('AC-4: moving a paused movie to a warning saves the scare as '
      'warned', (tester) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(104));
    await app.tapPlayPause(tester);

    await app.adjust(tester, _forward);

    expect(app.harness.alert.warned, [sessionMovie.jumpScares.first]);
    final saved = await app.saved();
    expect(saved?.position, seconds(119));
    expect(saved?.isPlaying, isFalse);
    expect(await app.nextUnwarned(), secondScare);
  });

  testWidgets('AC-5: moving back before a warned scare saves it as unwarned', (
    tester,
  ) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(117));
    await app.playTo(tester, seconds(125));
    expect(await app.nextUnwarned(), secondScare);

    await app.adjust(tester, _back);

    expect((await app.saved())?.position, seconds(110));
    expect(await app.nextUnwarned(), firstScare);
  });

  testWidgets('AC-6: pausing exactly at a warned scare keeps it warned', (
    tester,
  ) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(117));
    await app.playTo(tester, firstScare);

    await app.tapPlayPause(tester);

    expect((await app.saved())?.position, firstScare);
    expect(await app.nextUnwarned(), secondScare);
  });

  testWidgets('AC-7: while a movie just plays, only its warnings save', (
    tester,
  ) async {
    final app = await SavedSessionApp.watching(tester);
    app.store.calls.clear();
    final savedAtSeconds = <int>[];

    for (var second = 1; second < 600; second++) {
      final callsBefore = app.store.calls.length;
      app.harness.wallClock.advance(seconds(1));
      app.harness.clock.tickAt(seconds(second));
      await tester.pump();
      if (app.store.calls.length > callsBefore) savedAtSeconds.add(second);
    }

    expect(savedAtSeconds, [117, 297]);
    expect(app.store.calls, hasLength(2));
  });
}
