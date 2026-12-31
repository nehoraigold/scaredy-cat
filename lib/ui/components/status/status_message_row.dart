import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A [StatusMessage] as a row: its glyph, then its words.
class StatusMessageRow extends StatelessWidget {
  const StatusMessageRow(this.message, {super.key});

  final StatusMessage message;

  // A warning draws its words in the error color too, so the color is
  // never the only signal.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warning = message.isWarning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.statusCardGap,
      children: [
        ExcludeSemantics(
          child: GlyphIcon(
            message.glyph,
            color: warning ? scheme.error : scheme.secondary,
            size: const Size.square(AppSizes.statusCardIcon),
          ),
        ),
        Expanded(
          child: Text(
            message.text,
            style: AppContentTypography.statusMessage.copyWith(
              color: warning ? scheme.error : scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
