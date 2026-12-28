import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/settings_row.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_row.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'display_motion_harness.dart';

final _header = find.byType(ScreenHeader);
final _menuScreen = find.byType(SettingsScreen, skipOffstage: false);
final _row = inReduceMotionRow(find.byType(SettingsRow));

void main() {
  testWidgets('AC-4: with the phone off, a tap anywhere on the row turns it '
      'on, app-wide, and stores true', (tester) async {
    final app = await pumpDisplayMotion(tester);

    await tester.tapAt(tester.getTopLeft(_row) + const Offset(6, 6));
    await tester.pumpAndSettle();

    expect(switchValue(tester), isTrue);
    expect(isReducedAt(tester, _menuScreen), isTrue);
    expect(
      await app.preferenceStore.readBool(ReduceMotionPreference.key),
      isTrue,
    );
  });

  testWidgets('AC-5: with the phone on, a tap turns it off over both flags '
      'and stores false', (tester) async {
    useReduceMotionSetting(tester, reduceMotionSettings.values.last);
    final app = await pumpDisplayMotion(tester);

    await tapReduceMotion(tester);

    final media = MediaQuery.of(tester.element(_header));
    expect(switchValue(tester), isFalse);
    expect(media.disableAnimations, isFalse);
    expect(media.reduceMotion, isFalse);
    expect(isReducedAt(tester, _header), isFalse);
    expect(
      await app.preferenceStore.readBool(ReduceMotionPreference.key),
      isFalse,
    );
  });

  testWidgets('AC-11: a failed save flips back, shows the error card and '
      'leaves motion and the store unchanged', (tester) async {
    final app = await pumpShippedSettings(tester);
    app.preferenceStore.failWrites = true;
    await tester.tap(find.text('Display & Motion'));
    await tester.pumpAndSettle();

    await tapReduceMotion(tester);

    expect(switchValue(tester), isFalse);
    expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
    expect(isReducedAt(tester, _header), isFalse);
    expect(
      await app.preferenceStore.readBool(ReduceMotionPreference.key),
      isNull,
    );
  });

  testWidgets('AC-12: the row reads its title, help text and state as one '
      'switch node', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDisplayMotion(tester);

    expect(find.text(ReduceMotionRow.title), findsOneWidget);
    expect(find.text(ReduceMotionRow.helpText), findsOneWidget);
    final node = tester.getSemantics(_row);
    expect(node.label, '${ReduceMotionRow.title}\n${ReduceMotionRow.helpText}');
    expect(
      node,
      isSemantics(hasToggledState: true, isToggled: false, hasTapAction: true),
    );
    await tapReduceMotion(tester);
    expect(tester.getSemantics(_row), isSemantics(isToggled: true));
    semantics.dispose();
  });

  testWidgets('AC-15: at large text the help text wraps with no overflow and '
      'the row stays at least 48 dp tall', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDisplayMotion(tester);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(_row).height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
    final help = tester.renderObject<RenderParagraph>(
      find.text(ReduceMotionRow.helpText),
    );
    expect(help.didExceedMaxLines, isFalse);
  });
}
