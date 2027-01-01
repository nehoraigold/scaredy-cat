import 'package:flutter_test/flutter_test.dart';

import '../../architecture/source_file.dart';

/// The files #254 and #188 brought into the redesign.
const _redesigned = [
  'ui/components/buttons/button_label.dart',
  'ui/components/warnings/haptic_status_message.dart',
  'ui/components/warnings/notification_status_card.dart',
  'ui/components/warnings/notification_status_message.dart',
  'ui/components/glyphs/ready_glyph_paths.dart',
  'ui/components/buttons/secondary_action_button.dart',
  'ui/components/buttons/secondary_action_size.dart',
  'ui/components/status/status_card.dart',
  'ui/components/status/status_message.dart',
  'ui/screens/ready_screen.dart',
  'ui/screens/ready_screen/ready_checks.dart',
  'ui/screens/ready_screen/ready_layout.dart',
  'ui/screens/ready_screen/warning_test_offer_card.dart',
  'ui/screens/settings_area_screen/settings_save_error_card.dart',
];

final _sources = {
  for (final file in SourceFile.allUnder('lib')) file.libPath: file.source,
};

void main() {
  test('#254 AC-13: no Material icon, stock TextButton or BackButton, and '
      'no raw color', () {
    for (final path in _redesigned) {
      final source = _sources[path]!;
      expect(source, isNot(contains(RegExp(r'\bIcon\('))), reason: path);
      for (final banned in [
        'Icons.',
        'TextButton',
        'BackButton',
        'Color(0x',
        'surfaceContainer',
      ]) {
        expect(source, isNot(contains(banned)), reason: '$path: $banned');
      }
    }
  });
}
