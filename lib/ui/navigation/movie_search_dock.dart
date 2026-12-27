import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The app's bottom bar: [closed] (the now-playing bar and tab bar) while
/// search is closed, and the search field with a close button while it is
/// open. System Back closes search before it leaves the app.
class MovieSearchDock extends StatelessWidget {
  const MovieSearchDock({required this.closed, super.key});

  static const closeLabel = 'Close search';

  final Widget closed;

  @override
  Widget build(BuildContext context) {
    final search = context.watch<MovieSearch>();
    return PopScope(
      canPop: !search.isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) search.close();
      },
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.fade,
        transitionBuilder: _fadeAsNewChild,
        child: search.isOpen
            ? _FocusableWhileOpen(child: _searchRow(search))
            : closed,
      ),
    );
  }

  // Unlike the default, this doesn't key the fade by the child's key, so
  // reopening during the fade builds a new field, which takes focus, instead
  // of reusing the outgoing one, which has released it.
  static Widget _fadeAsNewChild(Widget child, Animation<double> animation) =>
      FadeTransition(opacity: animation, child: child);

  Widget _searchRow(MovieSearch search) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.dockEdge,
      AppSpacing.floatingBarGap,
      AppSpacing.dockEdge,
      0,
    ),
    child: Row(
      spacing: AppSpacing.dockGap,
      children: [
        Expanded(child: MovieSearchField(onChanged: search.updateQuery)),
        GlassIconButton(
          glyph: AppGlyph.close,
          semanticLabel: closeLabel,
          onPressed: search.close,
        ),
      ],
    ),
  );
}

/// The outgoing search row stays mounted for the whole fade. Releasing its
/// focus as soon as search closes starts the keyboard closing in the same
/// frame, so the bar slides down while it fades instead of after it.
class _FocusableWhileOpen extends StatelessWidget {
  const _FocusableWhileOpen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !context.select((MovieSearch search) => search.isOpen),
    child: child,
  );
}
