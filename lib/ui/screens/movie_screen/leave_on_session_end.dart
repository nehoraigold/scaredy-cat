import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

/// Leaves [movie]'s timer screen when its session ends on its own, as the
/// auto-end does a minute after the movie finishes.
class LeaveOnSessionEnd extends StatefulWidget {
  const LeaveOnSessionEnd({
    required this.movie,
    required this.child,
    super.key,
  });

  final Movie movie;
  final Widget child;

  @override
  State<LeaveOnSessionEnd> createState() => _LeaveOnSessionEndState();
}

class _LeaveOnSessionEndState extends State<LeaveOnSessionEnd> {
  late final MovieSelection _selection;

  @override
  void initState() {
    super.initState();
    _selection = context.read<MovieSelection>()..addListener(_onChanged);
  }

  // Manual exits pop before they clear, so by then this route is no longer
  // current and it never pops twice.
  void _onChanged() {
    if (!mounted || identical(_selection.value, widget.movie)) return;
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _selection.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
