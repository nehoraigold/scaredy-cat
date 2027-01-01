import 'dart:ui' show SemanticsFlag;

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import '../screens/movies_screen_harness.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'search_motion_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

final _tabNodes = find.semantics.byLabel(RegExp(r'Tab \d of \d'));
final _nowPlayingNodes = find.semantics.byLabel(RegExp('^Now playing'));
final _fieldNodes = find.semantics.byFlag(SemanticsFlag.isTextField);

/// Opens and closes search from each tab, and checks that the first frame of
/// each change is already the settled one.
Future<void> _expectCuts(WidgetTester tester, AppHarness app) async {
  usePhone(tester);
  await app.pump(tester);
  await tester.pumpAndSettle();
  final closed = barLook(tester);

  for (final tab in allTabs) {
    for (final close in searchClosers.values) {
      await tapTab(tester, tab);
      await tapSearchButton(tester);
      expect(searchProgress(tester), 1);
      expect(shownTab(tester), 0);
      expect(tabBar, findsNothing);
      expect(tester.getRect(searchField), closed['tab bar rect']);

      await close(tester);
      expect(barLook(tester), closed);
      expect(searchField, findsNothing);
      expectAtRestOn(tester, 'Movies');
    }
  }
}

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#546 AC-14: with $name search opens and closes in one frame', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _expectCuts(tester, AppHarness(SampleMovies.two));
    });
  }

  testWidgets('#546 AC-14: with the app\'s own Reduce motion on search opens '
      'and closes in one frame', (tester) async {
    final store = InMemoryPreferenceStore({
      SpoilerFreePreference.key: false,
      ReduceMotionPreference.key: true,
    });
    await _expectCuts(
      tester,
      AppHarness(SampleMovies.two, preferenceStore: store),
    );
  });

  for (final tab in allTabs) {
    testWidgets('#546 AC-17: from $tab, screen readers hear each change in '
        'its first frame', (tester) async {
      final semantics = tester.ensureSemantics();
      await playThenLeave(tester);
      await tapTab(tester, tab);
      expect(_tabNodes, findsExactly(2));
      expect(_nowPlayingNodes, findsOne);
      expect(
        tester.getSemantics(searchButton).hint,
        tab == 'Movies' ? '' : 'Opens the Movies tab',
      );

      await tapSearchButton(tester);
      expect(
        tester.getSemantics(searchButton),
        isSemantics(
          isButton: true,
          label: MovieSearchButton.closeLabel,
          hint: '',
        ),
      );
      expect(_tabNodes, findsNothing);
      expect(_nowPlayingNodes, findsNothing);
      await tester.pumpAndSettle();
      expect(_fieldNodes, findsOne);

      await tapSearchButton(tester);
      expect(
        tester.getSemantics(searchButton),
        isSemantics(isButton: true, label: MovieSearchField.hint, hint: ''),
      );
      expect(_fieldNodes, findsNothing);
      expect(_nowPlayingNodes, findsOne);

      // The tab bar has no width in that frame, and Flutter leaves out of
      // semantics what is clipped away, so each tab is heard once it shows.
      await tester.pump(ms(100));
      expect(_tabNodes, findsExactly(2));
      semantics.dispose();
    });
  }

  testWidgets('#546 AC-18: while opening, the leaving tabs and now-playing bar '
      'take no taps', (tester) async {
    usePhone(tester);
    await playThenLeave(tester);
    await tapSearchButton(tester);
    await tester.pump(ms(20));
    final tab = tester.getCenter(inBar(find.text('Settings')));
    expect(tester.getRect(tabBar).contains(tab), isTrue, reason: 'in view');

    await tester.tapAt(tab);
    await tester.tapAt(tester.getCenter(nowPlayingBar));
    await tester.tapAt(tester.getCenter(find.byType(NowPlayingToggle)));
    await tester.pumpAndSettle();

    expect(shownTab(tester), 0);
    expect(find.byType(MovieScreen), findsNothing);
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(searchOf(tester).isOpen, isTrue);
  });

  testWidgets('#546 AC-18: while opening, a tap on a leaving tab doesn\'t '
      'open the movie behind it', (tester) async {
    usePhone(tester);
    await AppHarness(scrollableMovies).pump(tester);
    await tapSearchButton(tester);
    await tester.pump(ms(20));

    await tester.tapAt(tester.getCenter(inBar(find.text('Settings'))));
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsNothing);
    expect(searchOf(tester).isOpen, isTrue);
  });

  testWidgets('#546 AC-19: while closing, a tap on Settings slides there as '
      'the bar goes on closing', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await openSearch(tester);
    await tapSearchButton(tester);
    await tester.pump(ms(100));

    await expectNoJump(tester, () => startSwitchTo(tester, 'Settings'));
    for (var time = ms(0); time < ms(140); time += ms(20)) {
      expect(
        searchProgress(tester),
        atPosition(slidePosition(time + ms(100), from: 1, to: 0)),
      );
      expect(pagePosition(tester), atPosition(slidePosition(time)));
      await tester.pump(ms(20));
    }
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('#546 AC-19: while closing, the now-playing toggle works', (
    tester,
  ) async {
    usePhone(tester);
    await playThenLeave(tester);
    await openSearch(tester);
    await tapSearchButton(tester);
    await tester.pump(ms(100));

    await tester.tap(find.byType(NowPlayingToggle));
    await tester.pump();

    expect(playbackOf(tester).isPlaying, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('#546 AC-19: while closing, the leaving field takes no taps and '
      'Back leaves the app', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await openSearch(tester);
    final calls = recordPlatformCalls(tester);
    await tapSearchButton(tester);
    await tester.pump(ms(20));

    await tester.tapAt(tester.getCenter(searchField));
    await tester.pump();
    expect(searchFieldFocused(tester), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.binding.handlePopRoute();
    expect(calls, contains('SystemNavigator.pop'));
    await tester.pumpAndSettle();
  });

  testWidgets('#546 E-1: the exact center of the button opens and closes '
      'search', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    final center = tester.getCenter(searchButton);
    expect(tester.getCenter(magnifyingGlass), center);

    for (final isOpen in [true, false]) {
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(searchOf(tester).isOpen, isOpen);
    }
  });
}
