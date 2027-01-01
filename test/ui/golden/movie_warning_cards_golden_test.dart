import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../app_harness.dart';
import '../screens/movie_warning_cards_harness.dart';
import 'golden_test_case.dart';

const _notAsked = BackgroundWarningAccess.notRequested;
const _allowed = BackgroundWarningAccess.allowed;
const _denied = BackgroundWarningAccess.denied;

final _screen = find.byType(MovieScreen);

/// Opens the page on a new install, so with Spoiler-free on.
Future<void> _open(
  WidgetTester tester,
  BackgroundWarningAccess access, {
  bool isUnavailable = false,
}) => openWarnedMovie(
  tester,
  app: AppHarness([warnedMovie], preferenceStore: InMemoryPreferenceStore()),
  backgroundAccess: access,
  isUnavailable: isUnavailable,
);

void main() {
  for (final (name, access, isUnavailable) in [
    ('not_asked', _notAsked, false),
    ('denied', _denied, false),
    ('offer', _allowed, false),
    ('no_vibration', _notAsked, true),
  ]) {
    testGolden(
      '#524 AC-42: the movie page with warnings $name',
      goldenFile: 'goldens/movie_screen_warnings_$name.png',
      subject: _screen,
      pumpState: (tester) =>
          _open(tester, access, isUnavailable: isUnavailable),
    );
  }

  for (final (name, access, card) in [
    ('not_asked', _notAsked, permissionCard),
    ('offer', _allowed, offerCard),
  ]) {
    testGolden(
      '#524 AC-43: the movie page with warnings $name at 2x text, scrolled '
      'to the card',
      goldenFile: 'goldens/movie_screen_warnings_${name}_2x_text.png',
      subject: _screen,
      pumpState: (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _open(tester, access);
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
      },
    );
  }
}
