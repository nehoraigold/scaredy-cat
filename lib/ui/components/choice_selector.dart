import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/sliding_pill.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// One choice out of a few, side by side in a dark capsule track, with a
/// [SlidingPill] behind the selected option. Screen readers hear one radio
/// group named [semanticLabel], with a radio button per option.
class ChoiceSelector extends StatelessWidget {
  const ChoiceSelector({
    required this.semanticLabel,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  /// The radio group's name, such as "Reduce motion".
  final String semanticLabel;

  /// One per option, in order.
  final List<String> labels;
  final int selectedIndex;

  /// Never called for the selected option, so choosing it again saves
  /// nothing.
  final ValueChanged<int> onSelected;

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  // The edge is a foreground decoration, as in SettingsSwitch, so it takes
  // no room from the options: the mockup's inset shadow takes none.
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.radioGroup,
    label: semanticLabel,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.selectorTrackPadding),
      decoration: BoxDecoration(
        color: AppSurfaceColors.selectorTrack,
        borderRadius: _capsule,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: AppSurfaceColors.selectorEdge,
          width: AppSizes.selectorEdge,
        ),
        borderRadius: _capsule,
      ),
      child: IntrinsicHeight(child: _cells(context)),
    ),
  );

  Widget _cells(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: SlidingPill(
          selectedIndex: selectedIndex,
          count: labels.length,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: _capsule,
          ),
        ),
      ),
      Row(children: [for (final index in labels.indexed) _option(index)]),
    ],
  );

  Widget _option((int, String) option) {
    final (index, label) = option;
    return Expanded(
      child: ChoiceSelectorOption(
        label: label,
        isSelected: index == selectedIndex,
        onTap: () {
          if (index != selectedIndex) onSelected(index);
        },
      ),
    );
  }
}
