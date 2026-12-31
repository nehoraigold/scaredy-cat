import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';

/// Tells the viewer a movie has no jump scares, so there is nothing to
/// start and they can relax.
class NoJumpScaresCard extends StatelessWidget {
  const NoJumpScaresCard({super.key});

  static const message = StatusMessage(
    AppGlyph.checkCircle,
    'No jump scares. Sit back and enjoy the movie.',
  );

  @override
  Widget build(BuildContext context) =>
      const StatusCard(message: message, stateKey: message);
}
