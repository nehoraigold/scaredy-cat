import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';

/// The [AppShell] with the app's tabs, search and now-playing bar.
class AppHome extends StatelessWidget {
  const AppHome({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
    destinations: appDestinations,
    bottomBar: (home, tabBar) => MovieSearchDock(
      home: home,
      nowPlaying: const NowPlayingSlot(),
      tabBar: tabBar,
    ),
    canSwipe: (context) => !context.select((MovieSearch s) => s.isOpen),
  );
}
