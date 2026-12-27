import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// One jump scare: its time and, when [visibility] allows, its type and a
/// description that stays hidden until tapped.
class JumpScareTile extends StatefulWidget {
  final JumpScare jumpScare;
  final ScareVisibility visibility;

  const JumpScareTile(this.jumpScare, {required this.visibility, super.key});

  static const collapsedIcon = Icons.expand_more_rounded;
  static const expandedIcon = Icons.expand_less_rounded;

  @override
  State<JumpScareTile> createState() => _JumpScareTileState();
}

class _JumpScareTileState extends State<JumpScareTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = JumpScareTypeStyle.of(widget.jumpScare.type);
    // The icon names the type too, so it hides along with the label.
    final leading = widget.visibility.intensity
        ? ExcludeSemantics(
            child: Icon(style.icon, color: style.color(theme.colorScheme)),
          )
        : null;
    final title = _title(theme, style.label);
    if (!widget.visibility.description) {
      return _plainTile(theme, leading: leading, title: title);
    }
    return _expandableTile(theme, leading: leading, title: title);
  }

  Widget _plainTile(
    ThemeData theme, {
    required Widget? leading,
    required Widget title,
  }) => ListTile(
    shape: _shape(theme.colorScheme),
    tileColor: theme.colorScheme.surfaceContainer,
    leading: leading,
    title: title,
  );

  Widget _expandableTile(
    ThemeData theme, {
    required Widget? leading,
    required Widget title,
  }) {
    final shape = _shape(theme.colorScheme);
    return ExpansionTile(
      // Its constructor defaults this to true, which beats the silent theme.
      enableFeedback: false,
      shape: shape,
      collapsedShape: shape,
      backgroundColor: theme.colorScheme.surfaceContainer,
      collapsedBackgroundColor: theme.colorScheme.surfaceContainer,
      iconColor: theme.colorScheme.onSurface,
      collapsedIconColor: theme.colorScheme.onSurface,
      leading: leading,
      title: title,
      trailing: Icon(
        _isExpanded ? JumpScareTile.expandedIcon : JumpScareTile.collapsedIcon,
      ),
      expandedAlignment: Alignment.centerLeft,
      childrenPadding: _descriptionPadding,
      onExpansionChanged: (value) => setState(() => _isExpanded = value),
      children: [_description(theme)],
    );
  }

  static const _descriptionPadding = EdgeInsets.only(
    left: AppSpacing.md,
    right: AppSpacing.md,
    bottom: AppSpacing.md,
  );

  static ShapeBorder _shape(ColorScheme scheme) => RoundedRectangleBorder(
    side: BorderSide(color: scheme.outline),
    borderRadius: BorderRadius.circular(AppRadius.card),
  );

  Widget _title(ThemeData theme, String typeLabel) => Wrap(
    spacing: AppSpacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        formatDuration(widget.jumpScare.time),
        style: theme.textTheme.titleLarge,
      ),
      if (widget.visibility.intensity)
        Text(typeLabel, style: AppTypography.muted(theme)),
    ],
  );

  Widget _description(ThemeData theme) =>
      Text(widget.jumpScare.description, style: AppTypography.muted(theme));
}
