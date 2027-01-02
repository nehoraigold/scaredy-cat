import 'dart:async';

import 'package:scaredy_cat/application/movies/reopenable_movie_list.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';

/// Each time the app comes back on screen, shows the list an automatic
/// download is holding, then downloads again if the last attempt is more
/// than [interval] old.
class MovieListReopenRefresh {
  MovieListReopenRefresh({
    required this._movies,
    required this._visibility,
    this._now = DateTime.now,
  }) : _wasVisible = _visibility.isVisible {
    _visibility.onChanged = _onVisibilityChanged;
  }

  static const interval = Duration(hours: 1);

  final ReopenableMovieList _movies;
  final AppVisibility _visibility;
  final DateTime Function() _now;
  bool _wasVisible;

  void dispose() => _visibility.dispose();

  void _onVisibilityChanged() {
    final isVisible = _visibility.isVisible;
    final isReopen = isVisible && !_wasVisible;
    _wasVisible = isVisible;
    if (!isReopen) return;
    _movies.showLatest();
    if (_isDownloadDue) unawaited(_movies.refreshAutomatically());
  }

  // A clock moved back gives a negative age, which is never due.
  bool get _isDownloadDue {
    final lastAttempt = _movies.lastDownloadAttemptAt;
    return lastAttempt == null || _now().difference(lastAttempt) > interval;
  }
}
