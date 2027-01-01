import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/choices/sliding_pill.dart';
import 'package:scaredy_cat/ui/components/text/longest_word_fit.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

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
        color: AppLook.of(context).surface.selectorTrack,
        borderRadius: _capsule,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: AppLook.of(context).surface.selectorEdge,
          width: AppSizes.selectorEdge,
        ),
        borderRadius: _capsule,
      ),
      // Measured out here because IntrinsicHeight can't hold a LayoutBuilder.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaler = _labelScaler(context, constraints.maxWidth);
          return IntrinsicHeight(child: _cells(context, scaler));
        },
      ),
    ),
  );

  // The largest scale, up to the user's, at which every label's longest
  // word fits its cell, so a label wraps only between words. All labels
  // share it, so the options keep one text size.
  TextScaler _labelScaler(BuildContext context, double width) {
    final fit = LongestWordFit(
      style: DefaultTextStyle.of(context).style
          .merge(AppContentTypography.selectorLabel),
      textDirection: Directionality.of(context),
    );
    final userScaler = MediaQuery.textScalerOf(context);
    final cellWidth = width / labels.length;
    return labels
        .map((label) => fit.scalerFor(label, userScaler, cellWidth))
        .reduce((a, b) => a.scale(1) <= b.scale(1) ? a : b);
  }

  Widget _cells(BuildContext context, TextScaler labelScaler) => Stack(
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
      Row(
        children: [
          for (final option in labels.indexed) _option(option, labelScaler),
        ],
      ),
    ],
  );

  Widget _option((int, String) option, TextScaler labelScaler) {
    final (index, label) = option;
    return Expanded(
      child: ChoiceSelectorOption(
        label: label,
        labelScaler: labelScaler,
        isSelected: index == selectedIndex,
        onTap: () {
          if (index != selectedIndex) onSelected(index);
        },
      ),
    );
  }
}
