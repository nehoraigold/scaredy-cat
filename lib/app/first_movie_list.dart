import 'dart:async';

import 'package:scaredy_cat/application/movie_list_controller.dart';
import 'package:scaredy_cat/application/movie_list_state.dart';
import 'package:scaredy_cat/domain/movie.dart';

/// The first list [controller] shows, however many loads fail before it.
Future<List<Movie>> firstMovieList(MovieListController controller) {
  final first = Completer<List<Movie>>();
  void completeOnceLoaded() {
    final state = controller.state;
    if (state is! MovieListLoaded) return;
    controller.removeListener(completeOnceLoaded);
    first.complete(state.movies);
  }

  controller.addListener(completeOnceLoaded);
  completeOnceLoaded();
  return first.future;
}
