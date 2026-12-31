import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tag.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_names.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_rows.dart';
import 'package:scaredy_cat/ui/theme/app_content_label_layout.dart';

/// A movie's content labels as tags, two rows at most. When some don't fit,
/// the last tag is "…" and the whole block is one tap target that asks for
/// the full list. Screen readers always hear every name.
class ContentLabelTags extends StatelessWidget {
  const ContentLabelTags(this.names, {required this.onShowAll, super.key});

  final List<String> names;

  /// Called only when some names are left out.
  final VoidCallback onShowAll;

  static const showAllHint = 'Show all labels';

  static String semanticsLabel(List<String> names) =>
      'Contains: ${ContentLabelNames.spoken(names)}';

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _fitted(context, constraints.maxWidth),
  );

  Widget _fitted(BuildContext context, double maxWidth) {
    final rows = ContentLabelRows(
      maxWidth: maxWidth,
      gap: AppContentLabelLayout.gap,
      widthOf: (text) => ContentLabelTag.widthOf(context, text, maxWidth),
    ).split(names);
    if (!ContentLabelRows.leavesSomeOut(rows)) {
      return _announced(child: _TagRows(rows, width: maxWidth));
    }
    return _announced(
      onTap: onShowAll,
      child: SilentTapTarget(
        onTap: onShowAll,
        borderRadius: ContentLabelTag.borderRadius,
        builder: (_, isPressed) =>
            _TagRows(rows, width: maxWidth, isMorePressed: isPressed),
      ),
    );
  }

  Widget _announced({required Widget child, VoidCallback? onTap}) => Semantics(
    container: true,
    button: onTap != null,
    label: semanticsLabel(names),
    hint: onTap == null ? null : showAllHint,
    onTap: onTap,
    excludeSemantics: true,
    child: child,
  );
}

class _TagRows extends StatelessWidget {
  const _TagRows(this.rows, {required this.width, this.isMorePressed = false});

  final List<List<String>> rows;
  final double width;
  final bool isMorePressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppContentLabelLayout.gap,
      children: [
        for (final row in rows)
          Row(
            spacing: AppContentLabelLayout.gap,
            children: [for (final text in row) _tag(context, text)],
          ),
      ],
    ),
  );

  // Exactly as wide as measured, so a text setting the measuring misses
  // scales the text down instead of overflowing the row.
  Widget _tag(BuildContext context, String text) => SizedBox(
    width: ContentLabelTag.widthOf(context, text, width),
    child: ContentLabelTag(
      text,
      isPressed: isMorePressed && text == ContentLabelRows.more,
    ),
  );
}
