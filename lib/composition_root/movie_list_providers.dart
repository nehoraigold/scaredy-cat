import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_reopen_refresh.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/composition_root/movie_results_providers.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';

/// The movie list, loaded at once, what the Movies tab shows of it, and in
/// backend builds the refresh that runs when the app is reopened.
abstract final class MovieListProviders {
  static List<SingleChildWidget> build({
    required MovieListSources sources,
    required AppVisibility Function() createAppVisibility,
    required DateTime Function() now,
  }) => [
    ChangeNotifierProvider(create: (_) => MovieRefreshNotices()),
    ChangeNotifierProvider(
      create: (context) {
        final controller = MovieListController(
          sources.reader,
          saved: sources.saved,
          failures: context.read<MovieRefreshNotices>(),
          canRefresh: sources.canRefresh,
          now: now,
        );
        unawaited(controller.load());
        return controller;
      },
    ),
    ...MovieResultsProviders.build(),
    if (sources.canRefresh)
      // Read by nothing: it lives for its side effects and its lifetime.
      Provider(
        lazy: false,
        create: (context) => MovieListReopenRefresh(
          movies: context.read<MovieListController>(),
          visibility: createAppVisibility(),
          now: now,
        ),
        dispose: (_, MovieListReopenRefresh refresh) => refresh.dispose(),
      ),
  ];
}
