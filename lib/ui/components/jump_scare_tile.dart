import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/ui/components/expandable_card_row.dart';
import 'package:scaredy_cat/ui/components/jump_scare_row.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One jump scare as a row in the Movie card: its type and time, with the
/// description hidden until tapped so the list never spoils the movie.
///
/// [followsDivider] is true for every row under a hairline. The mockup's
/// rows are 62 tall counting that line, so these rows give it 1 dp back.
class JumpScareTile extends StatelessWidget {
  const JumpScareTile(this.jumpScare, {this.followsDivider = false, super.key});

  final JumpScare jumpScare;
  final bool followsDivider;

  @override
  Widget build(BuildContext context) {
    final style = JumpScareTypeStyle.of(jumpScare.type);
    final time = formatDuration(jumpScare.time);
    return ExpandableCardRow(
      semanticsLabel: '$time, ${style.label}',
      header: (chevron) => JumpScareRow(
        style: style,
        time: time,
        followsDivider: followsDivider,
        trailing: chevron,
      ),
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
