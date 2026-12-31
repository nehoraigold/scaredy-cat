import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/ui/components/cards/card_hairline.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/expandable_section_card.dart';

/// A movie's jump scares in time order, in one card that opens and closes
/// under its "Jump scares" heading.
class ScareListCard extends StatelessWidget {
  const ScareListCard(
    this.jumpScares, {
    required this.showsTimes,
    required this.startsOpen,
    super.key,
  });

  static const heading = 'Jump scares';

  final List<JumpScare> jumpScares;
  final bool showsTimes;

  /// Read once, when the card is first built.
  final bool startsOpen;

  @override
  Widget build(BuildContext context) => ExpandableSectionCard(
    heading: heading,
    startsOpen: startsOpen,
    body: _rows(),
  );

  Widget _rows() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final jumpScare in JumpScareSchedule(jumpScares).inTimeOrder) ...[
        const CardHairline(),
        JumpScareTile(jumpScare, showsTime: showsTimes),
      ],
    ],
  );
}
