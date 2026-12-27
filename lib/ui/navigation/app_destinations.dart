import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/movie_search_button.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_sections.dart';

/// The app's bottom-navigation tabs, in display order.
final List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Movies',
    glyph: AppGlyph.movies,
    builder: (_) => const MainScreen(),
    dockAction: (_) => const MovieSearchButton(),
  ),
  AppDestination(
    label: 'Settings',
    glyph: AppGlyph.settings,
    builder: (_) => SettingsScreen(sections: settingsSections),
  ),
  AppDestination(
    label: 'About',
    glyph: AppGlyph.about,
    builder: (_) => const AboutScreen(),
  ),
];
