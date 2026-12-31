import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/ui/components/cards/expandable_card_row.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_row.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One jump scare as a row in the Movie card: its type, and its time when
/// [showsTime], with the description hidden until tapped so the list never
/// spoils the movie. A hidden time isn't read out either.
class JumpScareTile extends StatelessWidget {
  const JumpScareTile(this.jumpScare, {required this.showsTime, super.key});

  final JumpScare jumpScare;
  final bool showsTime;

  @override
  Widget build(BuildContext context) {
    final style = JumpScareTypeStyle.of(jumpScare.type);
    final time = showsTime ? formatDuration(jumpScare.time) : null;
    return ExpandableCardRow(
      semanticsLabel: [style.label, ?time].join(', '),
      header: (chevron) =>
          JumpScareRow(style: style, time: time, trailing: chevron),
      body: _description(context),
    );
  }

  static const _descriptionPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.rowStart + AppSizes.scareIcon + AppSpacing.scareRowGap,
    end: AppSpacing.rowStart,
    bottom: AppSpacing.rowStart,
  );

  Widget _description(BuildContext context) => Padding(
    padding: _descriptionPadding,
    child: Text(
      jumpScare.description,
      style: AppContentTypography.rowDetail.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
