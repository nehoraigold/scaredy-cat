import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';

/// Leaves the timer screen and ends the session: the one place that pops
/// before clearing.
abstract final class SessionExit {
  // Once this route has popped, a second tap in the same frame would
  // otherwise pop the app shell too. The session is cleared only after the
  // exit transition, so the screen doesn't flip to its idle layout while it
  // slides out, and the now-playing bar hides on the list.
  static void leave(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    final selection = context.read<MovieSelection>();
    Navigator.of(context).pop();
    unawaited(route.completed.then((_) => selection.clear()));
  }
}
