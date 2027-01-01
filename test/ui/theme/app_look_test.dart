import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../look/look_roles.dart';
import '../look/made_up_palette.dart';
import '../look/palette_fields.dart';

const _otherAccent = Color(0xFF00897B);

void main() {
  test('#541 AC-2: today\'s palette is AppColors, field by field', () {
    paletteFields(const AppPalette()).forEach((name, pair) {
      expect(pair.$1, pair.$2, reason: name);
    });
  });

  for (final (name, look) in [
    ('AC-2: today\'s look', AppLook.standard),
    ('AC-3: a made-up look', madeUpLook),
  ]) {
    test('#541 $name gives every role its own palette color', () {
      lookRoles(look).forEach((role, pair) {
        expect(pair.$1, pair.$2, reason: role);
      });
    });
  }

  test('#541 AC-3: the made-up look shares no color with today\'s, so a role '
      'still reading a constant would show', () {
    final fields = paletteFields(madeUpPalette);
    final today = {for (final (_, color) in fields.values) color};

    expect({
      for (final (color, _) in fields.values) color,
    }, hasLength(fields.length));
    fields.forEach((name, pair) {
      expect(today, isNot(contains(pair.$1)), reason: name);
      expect(pair.$1.a, pair.$2.a, reason: '$name has another alpha');
    });
  });

  test('#541 AC-3: the transparent fills are the same in every look', () {
    expect(AppSurfaceColors.sheetFill.a, 0);
    expect(AppSurfaceColors.raisedButtonFill.a, 0);
    expect(AppSurfaceColors.noInkHighlight.a, 0);
  });

  test('#541 AC-4: in the theme, only the palette reads AppColors', () {
    final readers = [
      for (final file in Directory('lib/ui/theme').listSync().cast<File>())
        if (file.readAsStringSync().contains('AppColors.'))
          file.uri.pathSegments.last,
    ];

    expect(readers, ['app_palette.dart']);
  });

  test('#541 AC-5: the theme carries one long-lived look and its scheme', () {
    expect(_lookIn(AppTheme.build()), same(AppLook.standard));
    expect(_lookIn(AppTheme.build()), same(_lookIn(AppTheme.build())));
    expect(AppTheme.build().colorScheme, AppLook.standard.colorScheme);

    final madeUp = AppTheme.build(look: madeUpLook);
    expect(_lookIn(madeUp), same(madeUpLook));
    expect(madeUp.colorScheme, madeUpLook.colorScheme);
  });

  testWidgets('#541 AC-5: under a theme with no look, it is today\'s', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    expect(
      AppLook.of(tester.element(find.byType(SizedBox).last)),
      same(AppLook.standard),
    );
  });

  test('#541 AC-5: a look is switched whole, never blended', () {
    final standard = AppLook.standard;

    expect(standard.lerp(madeUpLook, 0.49), same(standard));
    expect(standard.lerp(madeUpLook, 0.5), same(madeUpLook));
    expect(standard.lerp(null, 1), same(standard));
    expect(standard.copyWith(), same(standard));
  });

  test('#541 AC-6: a palette that changes only accentFill changes only what '
      'it feeds', () {
    final changed = lookRoles(
      AppLook(const AppPalette(accentFill: _otherAccent)),
    );
    final today = lookRoles(AppLook.standard);

    expect(changed['primary']!.$1, _otherAccent);
    expect(
      (changed['primaryButton gradient']!.$1 as Gradient).colors.first,
      _otherAccent,
    );
    for (final role in {
      ...today.keys,
    }..removeAll(['primary', 'primaryButton gradient'])) {
      expect(changed[role]!.$1, today[role]!.$1, reason: role);
    }
  });
}

AppLook? _lookIn(ThemeData theme) => theme.extension<AppLook>();
