import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

/// The app's bottom-navigation tabs, in display order.
final List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Movies',
    glyph: AppGlyph.movies,
    builder: (_) => const MainScreen(),
  ),
  AppDestination(
    label: 'Settings',
    glyph: AppGlyph.settings,
    builder: (_) => const SettingsScreen(),
  ),
];
