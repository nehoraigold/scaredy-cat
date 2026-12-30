import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/restorable_playback.dart';
import 'package:scaredy_cat/domain/restored_session.dart';
import 'package:scaredy_cat/domain/warning_lead_time.dart';

/// Remembers every session it was asked to continue.
class RecordingRestorablePlayback implements RestorablePlayback {
  final restored = <RestoredSession>[];

  /// Called on each restore, so a test can look at other state then.
  VoidCallback? onRestore;

  @override
  Duration leadTime = WarningLeadTime.standard.duration;

  @override
  void restore(RestoredSession session) {
    restored.add(session);
    onRestore?.call();
  }
}
