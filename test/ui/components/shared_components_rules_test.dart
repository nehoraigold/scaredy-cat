import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../architecture/source_file.dart';
import '../theme/contrast_ratio.dart';

// The fixed set from the #99 redesign, used only by the rollout check below.
// New components never join it, since every other rule scans the folder.
const _rolloutComponents = {
  'ui/components/primary_action_button.dart',
  'ui/components/playback_control.dart',
  'ui/components/app_header.dart',
  'ui/components/movie_row.dart',
  'ui/components/movie_search_field.dart',
  'ui/components/section_heading.dart',
  'ui/components/status_view.dart',
  'ui/components/secondary_action_button.dart',
};

final _sources = SourceFile.allUnder('lib');

Iterable<SourceFile> _components() =>
    _sources.where((file) => file.libPath.startsWith('ui/components/'));

void main() {
  test('AC-20: the new sizes stay at or above the spec tap targets', () {
    expect(AppSizes.actionButton, greaterThanOrEqualTo(56));
    expect(AppSizes.adjustTimeButtonHeight, greaterThanOrEqualTo(56));
    expect(AppSizes.playbackControl, greaterThanOrEqualTo(72));
  });

  test('AC-21: onPrimary on primary, the only pair used, reaches 4.5:1', () {
    const scheme = AppColorScheme.dark;

    expect(
      contrastRatio(scheme.onPrimary, scheme.primary),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('AC-22: the components read no providers', () {
    expect(_components(), isNotEmpty);
    for (final file in _components()) {
      expect(file.source, isNot(contains('package:provider/')));
      expect(file.source, isNot(contains('context.watch')));
      expect(file.source, isNot(contains('context.read')));
    }
  });

  // Each screen redesign (#103 for MoviesScreen, #104 for MovieScreen) adopts
  // these on purpose, and the rest wait for theirs. ReadyScreen (#110),
  // SettingsScreen (#71) and the warning test (#356) were designed with them.
  test('AC-22: no screen uses the new components before its redesign', () {
    const redesigned = {
      'ui/screens/movie_screen.dart',
      'ui/screens/movie_screen/expandable_section_card.dart',
      'ui/screens/movie_screen/movie_idle_layout.dart',
      'ui/screens/movie_screen/movie_timer_controls.dart',
      'ui/screens/movie_screen/movie_timer_layout.dart',
      'ui/screens/movie_screen/movie_watch_action.dart',
      'ui/screens/movies_screen.dart',
      'ui/screens/movies_screen/movies_heading.dart',
      'ui/screens/movies_screen/no_movies_view.dart',
      'ui/screens/ready_screen.dart',
      'ui/screens/ready_screen/ready_checks.dart',
      'ui/screens/ready_screen/ready_layout.dart',
      'ui/screens/ready_screen/warning_test_offer_card.dart',
      'ui/screens/settings_area_screen.dart',
      'ui/screens/settings_screen.dart',
      'ui/screens/warning_test_screen/things_to_check.dart',
      'ui/screens/warning_test_screen/warning_test_actions.dart',
    };
    final importers = _sources
        .where((file) => file.libPath.startsWith('ui/screens/'))
        .where((file) => !redesigned.contains(file.libPath))
        .where((file) => _rolloutComponents.any(file.source.contains));

    expect(importers.map((file) => file.libPath), isEmpty);
  });

  test('AC-18: the app title has no literal of its own', () {
    final app = _sources.singleWhere(
      (file) => file.libPath == 'composition_root/scaredy_cat_app.dart',
    );

    expect(app.source, isNot(contains("'ScaredyCat'")));
    expect(app.source, contains('title: appName'));
  });
}
