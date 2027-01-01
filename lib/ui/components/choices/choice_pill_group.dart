import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/selectable_capsule.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One choice out of several, as pills that wrap under a [title]. The
/// selected pill has a check, so it never relies on color. Screen readers
/// hear one radio group named [title], with a radio button per pill.
class ChoicePillGroup extends StatelessWidget {
  const ChoicePillGroup({
    required this.title,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final String title;

  /// One per pill, in order.
  final List<String> labels;
  final int selectedIndex;

  /// Never called for the selected pill, so tapping it changes nothing.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.radioGroup,
    label: title,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.rowGap,
      children: [
        ExcludeSemantics(child: _title(context)),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (index, label) in labels.indexed) _pill(index, label),
          ],
        ),
      ],
    ),
  );

  Widget _title(BuildContext context) => Text(
    title,
    style: AppContentTypography.sheetBody.copyWith(
      color: AppLook.of(context).surface.sheetBody,
    ),
  );

  Widget _pill(int index, String label) {
    final isSelected = index == selectedIndex;
    void onTap() {
      if (!isSelected) onSelected(index);
    }

    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      button: true,
      label: label,
      onTap: onTap,
      child: SelectableCapsule(
        label: label,
        isSelected: isSelected,
        glyph: isSelected ? AppGlyph.check : null,
        onTap: onTap,
      ),
    );
  }
}
