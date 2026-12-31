import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/components/status/status_message_row.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A brief warning floating at the top of a screen, on glass. A tap or a
/// swipe up past [AppSizes.noticeSwipeDismiss] calls [onDismiss]. The whole
/// notice is one live-region button for screen readers.
class TopNotice extends StatefulWidget {
  const TopNotice({required this.text, required this.onDismiss, super.key});

  final String text;
  final VoidCallback onDismiss;

  static String semanticsLabel(String text) => 'Dismiss: $text';

  @override
  State<TopNotice> createState() => _TopNoticeState();
}

class _TopNoticeState extends State<TopNotice> {
  static const _borderRadius = BorderRadius.all(
    Radius.circular(AppRadius.raisedCard),
  );

  double _dragged = 0;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    button: true,
    label: TopNotice.semanticsLabel(widget.text),
    onTap: widget.onDismiss,
    excludeSemantics: true,
    child: GestureDetector(
      dragStartBehavior: DragStartBehavior.down,
      onVerticalDragStart: (_) => _dragged = 0,
      onVerticalDragUpdate: (details) => _dragged += details.delta.dy,
      onVerticalDragEnd: (_) => _endDrag(),
      child: GlassSurface(
        borderRadius: _borderRadius,
        onTap: widget.onDismiss,
        child: _content(),
      ),
    ),
  );

  void _endDrag() {
    if (_dragged <= -AppSizes.noticeSwipeDismiss) widget.onDismiss();
  }

  Widget _content() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.noticeMinHeight),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.statusCardPadding),
      child: StatusMessageRow(
        StatusMessage(AppGlyph.scareWarning, widget.text, isWarning: true),
      ),
    ),
  );
}
