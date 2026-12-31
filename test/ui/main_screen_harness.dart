import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/composition_root/movie_results_providers.dart';
import 'package:scaredy_cat/data/movies/no_saved_movie_list.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';

import '../fakes/nothing_to_restore.dart';

/// Hosts [MainScreen] over a controller that has started loading from
/// [reader], the same way the composition root wires it: a backend build
/// that reads [saved] and reports failures to the notices.
class MainScreenHarness extends StatelessWidget {
  const MainScreenHarness(
    this.reader, {
    this.saved = const NoSavedMovieList(),
    super.key,
  });

  final MovieReader reader;
  final SavedMovieListReader saved;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ChangeNotifierProvider(create: (_) => MovieSearch()),
        ChangeNotifierProvider(create: (_) => MovieRefreshNotices()),
        ChangeNotifierProvider(create: (_) => nothingToRestore()),
        Provider<ScareVisibility>.value(value: ScareVisibility.everything),
        ChangeNotifierProvider(
          create: (context) {
            final controller = MovieListController(
              reader,
              saved: saved,
              failures: context.read<MovieRefreshNotices>(),
              canRefresh: true,
            );
            unawaited(controller.load());
            return controller;
          },
        ),
        ...MovieResultsProviders.build(),
      ],
      child: const MaterialApp(home: Scaffold(body: MainScreen())),
    );
  }
}
