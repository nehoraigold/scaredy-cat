import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../fakes/sample_setting.dart';
import '../ui/app_harness.dart';
import '../ui/screens/settings_mockup_menu.dart';

SettingsMenu _providedMenu(WidgetTester tester) => Provider.of<SettingsMenu>(
  tester.element(find.byType(SettingsScreen, skipOffstage: false)),
  listen: false,
);

ScaredyCatApp _withDefaults(ScaredyCatApp built) => ScaredyCatApp(
  movieListSources: built.movieListSources,
  createPlaybackClock: built.createPlaybackClock,
  jumpScareAlert: built.jumpScareAlert,
  hapticDevice: built.hapticDevice,
  tapFeedback: built.tapFeedback,
  backgroundWarningPermission: built.backgroundWarningPermission,
  backgroundWarningScheduler: built.backgroundWarningScheduler,
  warningTestSender: built.warningTestSender,
  warningDestination: built.warningDestination,
  createAppVisibility: built.createAppVisibility,
  createAppUse: built.createAppUse,
  createAutoEndTimer: built.createAutoEndTimer,
  preferenceStore: built.preferenceStore,
  screenWakeLock: built.screenWakeLock,
);

void main() {
  testWidgets('AC-13: the app provides the exact menu it was given', (
    tester,
  ) async {
    final app = AppHarness(const [])..settingsMenu = mockupSettingsMenu;
    await app.pump(tester);

    expect(_providedMenu(tester), same(mockupSettingsMenu));
  });

  testWidgets('AC-13, E-12: by default the menu is empty', (tester) async {
    final built = AppHarness(const []).build();
    final bare = _withDefaults(built);
    await tester.pumpWidget(bare);
    await tester.pump();

    expect(bare.settingsMenu, same(SettingsMenu.empty));
    expect(_providedMenu(tester), same(SettingsMenu.empty));
  });

  test('AC-13: the app holds the store it was given, and a setting built '
      'from it writes through it', () async {
    final app = AppHarness(const []);
    final built = app.build();
    final setting = SampleSetting(built.preferenceStore);
    addTearDown(setting.dispose);

    await setting.setOn(value: true);

    expect(built.preferenceStore, same(app.preferenceStore));
    expect(await app.preferenceStore.readBool(SampleSetting.key), isTrue);
  });
}
