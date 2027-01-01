import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/movie_builder.dart';
import '../pressed_fill_probe.dart';
import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

const _scare = JumpScare(
  time: Duration(seconds: 65),
  description: 'Door slams',
  type: JumpScareType.major,
);

/// Each card row, by the type its pressed fill is found under.
final _cardRows = <Type, Widget>{
  MovieRow: MovieRow(
    movie: buildMovie(title: 'Alien', jumpScares: const [_scare]),
    showsScareCount: true,
    onTap: () {},
  ),
  SettingsRow: SettingsRow(
    title: 'Dim',
    trailing: const SizedBox.shrink(),
    onTap: () {},
  ),
  JumpScareTile: const JumpScareTile(_scare, showsTime: true),
};

/// Each control that fades in `surfaceHigh`, by its type.
final _surfaceHighControls = <Type, Widget>{
  GlassIconButton: GlassIconButton(
    glyph: AppGlyph.back,
    semanticLabel: 'Back',
    onPressed: () {},
  ),
  SkipButton: SkipButton(
    offset: const Duration(seconds: 5),
    onPressed: () {},
    onHold: () => null,
  ),
};

/// Those that can also be held. Like a nested target, they show a press only
/// once `kPressTimeout` has passed with no winner between tap and long press.
const _holdableControls = {SkipButton};

Color _glassPressed(WidgetTester tester, Finder fill) =>
    Theme.of(tester.element(fill)).colorScheme.surfaceContainerHighest;

void main() {
  for (final MapEntry(key: type, value: row) in _cardRows.entries) {
    testWidgets('AC-2a: a pressed $type fades rowPressed in and out over '
        'quick', (tester) async {
      await pumpComponent(tester, row);
      final scope = find.byType(type);

      await expectPressFades(
        tester,
        target: scope,
        fill: pressedFillIn(scope),
        full: AppSurfaceColors.rowPressed,
      );
    });
  }

  for (final MapEntry(key: type, value: control)
      in _surfaceHighControls.entries) {
    testWidgets('AC-2b: a pressed $type fades surfaceHigh in and out over '
        'quick', (tester) async {
      await pumpComponent(tester, control);
      final scope = find.byType(type);
      final fill = pressedFillIn(scope);

      await expectPressFades(
        tester,
        target: scope,
        fill: fill,
        full: _glassPressed(tester, fill),
        nested: _holdableControls.contains(type),
      );
    });
  }

  testWidgets('AC-2b: the pressed now-playing bar fades surfaceHigh in and '
      'out over quick', (tester) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    final bar = find.byType(NowPlayingBar);
    final fill = pressedFillIn(bar, first: true);

    await expectPressFades(
      tester,
      target: find.text(barTitle),
      fill: fill,
      full: _glassPressed(tester, fill),
    );
  });

  testWidgets('AC-2b: the pressed now-playing toggle fades a ringTrack disc '
      'in and out over quick', (tester) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    final toggle = find.byType(NowPlayingToggle);

    await expectPressFades(
      tester,
      target: toggle,
      fill: pressedFillIn(toggle),
      full: AppGlassColors.ringTrack,
      nested: true,
    );
  });

  testWidgets('AC-2c: the pressed primary button fades primaryPressed in and '
      'out over quick', (tester) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: 'Start', onPressed: () {}),
    );
    final button = find.byType(PrimaryActionButton);

    await expectPressFades(
      tester,
      target: button,
      fill: pressedFillIn(button),
      full: AppSurfaceColors.primaryPressed,
    );
  });

  testWidgets('AC-2c: the pressed secondary button fades secondaryPressed in '
      'and out over quick', (tester) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(label: 'Test vibration', onPressed: () {}),
    );
    final button = find.byType(SecondaryActionButton);

    await expectPressFades(
      tester,
      target: button,
      fill: pressedFillIn(button),
      full: AppSurfaceColors.secondaryPressed,
    );
  });
}
