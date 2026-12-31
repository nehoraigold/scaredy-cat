import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The one layout for full-screen loading, error and empty states, placed
/// by [alignment] and inset by [padding].
///
/// [leading] is hidden from screen readers, so the text alone carries the
/// meaning, and [title] and [detail] are announced together as one live
/// region.
class StatusView extends StatelessWidget {
  const StatusView({
    required this.detail,
    this.leading,
    this.title,
    this.detailTrailing = const [],
    this.action,
    this.alignment = Alignment.center,
    this.padding = const EdgeInsets.all(AppSpacing.screenEdge),
    super.key,
  });

  final Widget? leading;
  final String detail;
  final String? title;

  /// Decoration after [detail], such as loading dots. Never read out, so the
  /// live region's label stays [detail] while it changes.
  final List<InlineSpan> detailTrailing;
  final Widget? action;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final action = this.action;
    // Scrolls so long copy never clips at large text scales.
    return Align(
      alignment: alignment,
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.statusGap,
          children: [
            if (leading != null)
              ExcludeSemantics(child: Center(child: leading)),
            _message(Theme.of(context).colorScheme),
            ?action,
          ],
        ),
      ),
    );
  }

  Widget _message(ColorScheme colors) {
    final title = this.title;
    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.statusDetailGap,
          children: [
            if (title != null)
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.statusTitle.copyWith(
                  color: colors.onSurface,
                ),
              ),
            _detail(colors),
          ],
        ),
      ),
    );
  }

  Widget _detail(ColorScheme colors) {
    final style = AppContentTypography.statusDetail.copyWith(
      color: colors.onSurfaceVariant,
    );
    if (detailTrailing.isEmpty) {
      return Text(detail, textAlign: TextAlign.center, style: style);
    }
    return Text.rich(
      TextSpan(text: detail, children: detailTrailing),
      semanticsLabel: detail,
      textAlign: TextAlign.center,
      style: style,
    );
  }
}
