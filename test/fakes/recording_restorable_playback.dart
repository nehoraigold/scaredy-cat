import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/restorable_playback.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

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
