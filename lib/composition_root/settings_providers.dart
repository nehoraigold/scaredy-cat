import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/composition_root/setting_provider.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// The saved choices that depend on nothing but the store: those in Settings,
/// each skip arrow's amount, and the [ScareVisibility] that Spoiler-free sets.
abstract final class SettingsProviders {
  static List<SingleChildWidget> build(PreferenceStore preferenceStore) => [
    ChangeNotifierProvider(create: (_) => SettingsSaveStatus()),
    SettingProvider.of(WarningLeadTimePreference.new, store: preferenceStore),
    SettingProvider.of(ScareFilterPreference.new, store: preferenceStore),
    // Lazy, so a build with no backend, where nothing uses these two, never
    // reads them.
    SettingProvider.of(CrashReportsPreference.new, store: preferenceStore),
    SettingProvider.of(UsageDataPreference.new, store: preferenceStore),
    // Read at startup, not when the first Movie page opens, or that page
    // would flash its spoiler-free look with the setting off.
    SettingProvider.of(
      SpoilerFreePreference.new,
      store: preferenceStore,
      lazy: false,
    ),
    ProxyProvider<SpoilerFreePreference, ScareVisibility>(
      update: (_, preference, _) => preference.visibility,
    ),
    // Also read at startup, or the timer would open on the standard amounts
    // and then change to the saved ones.
    SettingProvider.of(
      BackSkipPreference.new,
      store: preferenceStore,
      lazy: false,
    ),
    SettingProvider.of(
      ForwardSkipPreference.new,
      store: preferenceStore,
      lazy: false,
    ),
  ];
}
