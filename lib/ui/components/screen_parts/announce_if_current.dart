import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Has screen readers say [message], unless another route covers [context].
/// There, the covering route's own live regions already say it.
void announceIfCurrent(BuildContext context, String message) {
  if (ModalRoute.isCurrentOf(context) == false) return;
  unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ),
  );
}
