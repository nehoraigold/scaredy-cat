import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../architecture/source_file.dart';
import '../../tooling/design_docs.dart';

/// The files #254 and #188 brought into the redesign.
const _redesigned = [
  'ui/components/button_label.dart',
  'ui/components/haptic_status_message.dart',
  'ui/components/notification_status_card.dart',
  'ui/components/notification_status_message.dart',
  'ui/components/ready_glyph_paths.dart',
  'ui/components/secondary_action_button.dart',
  'ui/components/secondary_action_size.dart',
  'ui/components/status_card.dart',
  'ui/components/status_message.dart',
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

  test('#254 AC-12: the docs carry Ready, the status cards, the sizes and '
      'the route rule', () {
    final design = readDesignDocs();
    final architecture = File('docs/ARCHITECTURE.md').readAsStringSync();

    for (final name in [
      'StatusCard',
      'NotificationStatusCard',
      'WarningTestOfferCard',
      'TextActionButton',
      'SecondaryActionSize',
      'readyStackGap',
    ]) {
      expect(design, contains(name), reason: name);
    }
    expect(design, isNot(contains('keeps its Material icon until #203')));
    expect(design, isNot(contains('(Ready adopts it in #203)')));
    expect(
      architecture,
      contains(
        'A tap that pushes or pops a route acts only when '
        'ModalRoute.isCurrentOf is true, so two taps in one frame act once '
        '(why: #254).',
      ),
    );
  });
}
