import 'package:flutter/foundation.dart';

import 'package:scaredy_cat/domain/movie.dart';

/// The movie the viewer chose to watch; playback follows it.
class MovieSelection extends ChangeNotifier implements ValueListenable<Movie?> {
  Movie? _value;

  @override
  Movie? get value => _value;

  void select(Movie movie) {
    if (identical(movie, _value)) return;
    _value = movie;
    notifyListeners();
  }
}
