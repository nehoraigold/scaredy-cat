import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/collapsible_section.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The Movie screen's scare list before the timer starts, inside a section
/// that shows no count, so nothing is revealed until the viewer asks.
class MovieScareList extends StatelessWidget {
  const MovieScareList({
    required this.jumpScares,
    required this.visibility,
    required this.initiallyExpanded,
    super.key,
  });

  /// In time order.
  final List<JumpScare> jumpScares;
  final ScareVisibility visibility;
  final bool initiallyExpanded;

  static const heading = 'Jump scares';
  static const emptyText = 'No jump scares listed';

  @override
  Widget build(BuildContext context) => CollapsibleSection(
    title: heading,
    initiallyExpanded: initiallyExpanded,
    child: jumpScares.isEmpty ? _empty(context) : _tiles(),
  );

  Widget _empty(BuildContext context) => Text(
    emptyText,
    textAlign: TextAlign.center,
    style: AppTypography.muted(Theme.of(context)),
  );

  Widget _tiles() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      for (final jumpScare in jumpScares)
        JumpScareTile(jumpScare, visibility: visibility),
    ],
  );
}
