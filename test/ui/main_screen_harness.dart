import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_list_controller.dart';
import 'package:scaredy_cat/application/movie_refresh_notices.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/data/no_saved_movie_list.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';

import '../fakes/recording_refresh_failure_reporter.dart';

/// Hosts [MainScreen] over a controller that has started loading from
/// [reader], the same way the composition root wires it.
class MainScreenHarness extends StatelessWidget {
  const MainScreenHarness(this.reader, {super.key});

  final MovieReader reader;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ChangeNotifierProvider(create: (_) => MovieSearch()),
        ChangeNotifierProvider(create: (_) => MovieRefreshNotices()),
        ChangeNotifierProvider(
          create: (_) {
            final controller = MovieListController(
              reader,
              failures: RecordingRefreshFailureReporter(),
              canRefresh: true,
              saved: const NoSavedMovieList(),
            );
            unawaited(controller.load());
            return controller;
          },
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: MainScreen())),
    );
  }
}
