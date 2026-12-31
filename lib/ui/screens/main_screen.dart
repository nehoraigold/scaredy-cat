import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/application/playback/session_restorer.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/main_screen/refresh_notice_host.dart';
import 'package:scaredy_cat/ui/screens/main_screen/restored_timer_opener.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

/// The Movies tab: the loading, failed or loaded view, which cross-fade as
/// the state changes, under the notice of a failed refresh. A new list on
/// the loaded view updates in place. A loaded list waits for a session being
/// restored, so it never flashes before the timer opens.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final movieList = context.watch<MovieListController>();
    final isRestoring = context.select(
      (SessionRestorer restorer) => restorer.isRestoring,
    );
    final view = _view(movieList, isRestoring: isRestoring);
    return Stack(
      children: [
        const RestoredTimerOpener(),
        Positioned.fill(child: FadeSwitcher(child: view)),
        const Align(alignment: Alignment.topCenter, child: RefreshNoticeHost()),
      ],
    );
  }

  static Widget _view(
    MovieListController movieList, {
    required bool isRestoring,
  }) => switch (movieList.state) {
    MovieListLoading() => const MovieListLoadingView(),
    MovieListLoaded() when isRestoring => const MovieListLoadingView(),
    MovieListLoaded() => MoviesScreen(
      onRefresh: movieList.canRefresh ? movieList.refresh : null,
    ),
    MovieListFailed(:final failure) => MovieLoadErrorView(
      failure,
      onRetry: movieList.load,
    ),
  };
}
