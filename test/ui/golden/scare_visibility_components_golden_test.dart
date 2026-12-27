import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/collapsible_section.dart';
import 'package:scaredy_cat/ui/components/next_scare_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_visibilities.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 200);

const _scare = JumpScare(
  time: Duration(minutes: 31, seconds: 5),
  description: 'A figure appears in the mirror.',
  type: JumpScareType.major,
);

Widget _section({required bool initiallyExpanded}) => CollapsibleSection(
  title: 'Jump scares',
  initiallyExpanded: initiallyExpanded,
  child: const Text('Section content'),
);

final _cases = <String, Widget>{
  'collapsible_section_collapsed': _section(initiallyExpanded: false),
  'collapsible_section_expanded': _section(initiallyExpanded: true),
  'next_scare_card_without_description': NextScareCard(
    scare: _scare,
    visibility: visibilityWith(revealEverything, description: false),
  ),
  'next_scare_card_with_description': const NextScareCard(
    scare: _scare,
    visibility: revealEverything,
  ),
};

void main() {
  for (final MapEntry(key: name, value: component) in _cases.entries) {
    testGolden(
      '#108 AC-46: $name',
      goldenFile: 'goldens/components/$name.png',
      surface: _surfaceSize,
      pumpState: (tester) => tester.pumpWidget(
        GoldenFrame(
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenEdge),
            child: Center(child: component),
          ),
        ),
      ),
    );
  }
}
