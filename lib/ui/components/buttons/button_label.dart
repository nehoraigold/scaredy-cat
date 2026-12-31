import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// An action button's content: the centered [label], after an optional
/// [glyph] of [glyphSize].
class ButtonLabel extends StatelessWidget {
  const ButtonLabel({
    required this.label,
    required this.glyphSize,
    this.glyph,
    super.key,
  });

  final String label;
  final double glyphSize;
  final AppGlyph? glyph;

  // The button sets IconTheme to its foreground for the current state, so
  // the glyph dims with the label when disabled.
  @override
  Widget build(BuildContext context) {
    final text = Text(label, textAlign: TextAlign.center);
    final glyph = this.glyph;
    if (glyph == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.buttonIconGap,
      children: [
        GlyphIcon(
          glyph,
          color: IconTheme.of(context).color!,
          size: Size.square(glyphSize),
        ),
        Flexible(child: text),
      ],
    );
  }
}
