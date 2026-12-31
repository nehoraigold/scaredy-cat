import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

// Tall enough for the not-asked card, whose 18 dp button label wraps.
const _surfaceSize = Size(360, 280);

const _states = {
  'not_asked': BackgroundWarningAccess.notRequested,
  'allowed': BackgroundWarningAccess.allowed,
  'denied': BackgroundWarningAccess.denied,
};

void main() {
  for (final MapEntry(key: name, value: access) in _states.entries) {
    testGolden(
      'notification status card, $name',
      goldenFile: 'goldens/components/notification_status_card_$name.png',
      surface: _surfaceSize,
      pumpState: (tester) => tester.pumpWidget(
        GoldenFrame(
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenEdge),
            child: Center(
              child: NotificationStatusCard(access: access, onTurnOn: () {}),
            ),
          ),
        ),
      ),
    );
  }
}
