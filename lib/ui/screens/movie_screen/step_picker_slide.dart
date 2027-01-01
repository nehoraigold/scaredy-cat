import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';

/// The finger that opened a `StepPicker`, or that pressed one of its options
/// later: marks the amount under it and picks that amount when it lifts.
class StepPickerSlide implements HoldSlide {
  StepPickerSlide({
    required this._amountAt,
    required this._onMarked,
    required this._onPicked,
  });

  final SkipAmount? Function(Offset globalPosition) _amountAt;

  /// Called when [marked] changes.
  final VoidCallback _onMarked;
  final ValueChanged<SkipAmount> _onPicked;

  SkipAmount? _marked;
  bool _hasEnded = false;

  /// The amount that lifting the finger now would pick.
  SkipAmount? get marked => _marked;

  /// Whether the finger lifted, was cancelled or lost its picker.
  bool get hasEnded => _hasEnded;

  /// From now on the finger does nothing. Call it when the picker closes.
  void end() => _hasEnded = true;

  @override
  void moveTo(Offset globalPosition) {
    if (_hasEnded) return;
    _mark(_amountAt(globalPosition));
  }

  // Never looks for the amount again, so what is picked is what was marked.
  @override
  void release() {
    if (_hasEnded) return;
    end();
    final picked = _marked;
    if (picked != null) _onPicked(picked);
  }

  @override
  void cancel() {
    if (_hasEnded) return;
    end();
    _mark(null);
  }

  void _mark(SkipAmount? amount) {
    if (amount == _marked) return;
    _marked = amount;
    _onMarked();
  }
}
