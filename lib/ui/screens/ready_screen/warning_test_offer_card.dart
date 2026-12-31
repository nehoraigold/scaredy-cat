import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/buttons/text_action_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Ready's one-time offer to test background warnings: the only place that
/// knows its words.
class WarningTestOfferCard extends StatelessWidget {
  const WarningTestOfferCard({
    required this.onTest,
    required this.onNotNow,
    super.key,
  });

  static const message = StatusMessage(
    AppGlyph.vibrate,
    'Make sure you will feel warnings with your phone locked.',
  );
  static const testLabel = 'Test warnings';
  static const notNowLabel = 'Not now';

  final VoidCallback onTest;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) => StatusCard(
    message: message,
    stateKey: message,
    action: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        SecondaryActionButton(
          label: testLabel,
          onPressed: onTest,
          size: SecondaryActionSize.inCard,
        ),
        TextActionButton(label: notNowLabel, onPressed: onNotNow),
      ],
    ),
  );
}
