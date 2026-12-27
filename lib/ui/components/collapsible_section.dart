import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A tappable card header that shows or hides [child] below it. The expanded
/// state lasts only while the section is on screen, and a collapsed child is
/// not in the tree at all.
class CollapsibleSection extends StatefulWidget {
  const CollapsibleSection({
    required this.title,
    required this.initiallyExpanded,
    required this.child,
    super.key,
  });

  final String title;
  final bool initiallyExpanded;
  final Widget child;

  static const collapsedIcon = Icons.expand_more_rounded;
  static const expandedIcon = Icons.expand_less_rounded;

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  late bool _isExpanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final body = _isExpanded ? _body() : const SizedBox(width: double.infinity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(Theme.of(context)),
        // AnimatedSize asserts on a zero duration, so reduced motion skips it.
        if (MediaQuery.disableAnimationsOf(context))
          body
        else
          AnimatedSize(
            duration: AppMotion.fade,
            alignment: Alignment.topCenter,
            child: body,
          ),
      ],
    );
  }

  void _toggle() => setState(() => _isExpanded = !_isExpanded);

  // Excluding the tile's own semantics drops its tap action too, so the
  // header node carries it.
  Widget _header(ThemeData theme) => Semantics(
    button: true,
    expanded: _isExpanded,
    label: widget.title,
    onTap: _toggle,
    excludeSemantics: true,
    child: ListTile(
      // Its constructor's default would beat the silent theme.
      enableFeedback: false,
      onTap: _toggle,
      minTileHeight: AppSizes.primaryActionHeight,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      tileColor: theme.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      title: Text(widget.title, style: theme.textTheme.titleLarge),
      trailing: Icon(
        _isExpanded
            ? CollapsibleSection.expandedIcon
            : CollapsibleSection.collapsedIcon,
        color: theme.colorScheme.onSurface,
      ),
    ),
  );

  Widget _body() => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: widget.child,
  );
}
