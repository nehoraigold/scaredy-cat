import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/components/text/whole_word_text.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_line.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The top of a pushed screen: the round glass back button, then the
/// [title] with any [details] under it, start-aligned.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    required this.title,
    this.details = const <MovieDetailLine>[],
    this.belowDetails,
    this.maxLines,
    this.trailing,
    this.wrapTitle,
    this.wrapBack,
    this.onBack,
    super.key,
  });

  final String title;
  final List<MovieDetailLine> details;

  /// Under the title and [details], in line with them. Null adds nothing.
  final Widget? belowDetails;

  /// Null lets the title wrap freely. Otherwise it ellipsizes.
  final int? maxLines;

  /// Shown after the title, at the row's end; it fades in and out as it
  /// comes and goes.
  final Widget? trailing;

  /// Wraps the title, for example in a mask. Null shows it as is.
  final Widget Function(Widget title)? wrapTitle;

  /// Wraps the back button, for example in a tap region. Null shows it as is.
  final Widget Function(Widget back)? wrapBack;

  /// Replaces the back button's `Navigator.maybePop`. Null keeps it.
  final VoidCallback? onBack;

  static const _trailingGap = EdgeInsetsDirectional.only(
    start: AppSpacing.headerGap,
  );

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _backButton(context),
      const SizedBox(width: AppSpacing.headerGap),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_title(context), ..._details(), ?belowDetails],
        ),
      ),
      _trailing(),
    ],
  );

  // The gap goes with the trailing widget, so without one the title keeps
  // the full width.
  Widget _trailing() {
    final trailing = this.trailing;
    return FadeSwitcher(
      child: trailing == null
          ? const SizedBox.shrink()
          : Padding(padding: _trailingGap, child: trailing),
    );
  }

  Widget _backButton(BuildContext context) {
    final button = GlassIconButton(
      glyph: AppGlyph.back,
      dimension: AppSizes.backButton,
      semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => _back(context),
    );
    return wrapBack?.call(button) ?? button;
  }

  // maybePop, as system Back does, so a route that can't pop stays put. Once
  // this route has popped, a second tap in the same frame would otherwise
  // pop the screen beneath it too, even through [onBack].
  void _back(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) == false) return;
    final onBack = this.onBack;
    if (onBack != null) return onBack();
    unawaited(Navigator.maybePop(context));
  }

  Widget _title(BuildContext context) {
    final title = _plainTitle(context);
    return wrapTitle?.call(title) ?? title;
  }

  Widget _plainTitle(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.titleVertical),
    child: Semantics(
      header: true,
      child: WholeWordText(
        title,
        style: Theme.of(context).textTheme.headlineLarge,
        textAlign: TextAlign.start,
        maxLines: maxLines,
      ),
    ),
  );

  List<Widget> _details() => [
    if (details.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.detailTop),
      MovieDetails(details),
    ],
  ];
}
