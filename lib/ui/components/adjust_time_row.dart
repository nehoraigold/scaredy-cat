import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The adjust-time buttons, minus on the left and plus on the right like a
/// timeline. They wrap to two rows of two when large text no longer fits or,
/// with [isCompact], only when they would get too narrow to tap.
class AdjustTimeRow extends StatelessWidget {
  const AdjustTimeRow({
    required this.canMoveBack,
    required this.canMoveForward,
    required this.onAdjust,
    this.isCompact = false,
    super.key,
  });

  static const offsets = [
    Duration(seconds: -30),
    Duration(seconds: -15),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ];

  /// What screen readers announce after a move. Only the time, never a scare.
  static String movedTo(Duration position) =>
      'Moved to ${formatDuration(position)}';

  final bool canMoveBack;
  final bool canMoveForward;
  final ValueChanged<Duration> onAdjust;

  /// Saves height on a short screen: the labels scale down to stay in one row.
  final bool isCompact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final buttons = [for (final offset in offsets) _button(offset)];
      if (_fitsOneRow(context, constraints.maxWidth)) return _row(buttons);
      final half = buttons.length ~/ 2;
      return Column(
        children: [
          _row(buttons.sublist(0, half)),
          const SizedBox(height: AppSpacing.sm),
          _row(buttons.sublist(half)),
        ],
      );
    },
  );

  bool _fitsOneRow(BuildContext context, double maxWidth) {
    final gaps = AppSpacing.sm * (offsets.length - 1);
    final minWidth = isCompact
        ? AppTimerLayout.oneRowButtonMinWidth
        : MediaQuery.textScalerOf(context)
              .scale(AppSizes.adjustTimeButtonMinWidth);
    return (maxWidth - gaps) / offsets.length >= minWidth;
  }

  Widget _button(Duration offset) {
    final isEnabled = offset.isNegative ? canMoveBack : canMoveForward;
    return AdjustTimeButton(
      offset: offset,
      onPressed: isEnabled ? () => onAdjust(offset) : null,
      labelInset: isCompact ? AppSpacing.xs : AppSpacing.sm,
    );
  }

  Widget _row(List<Widget> buttons) => Row(
    children: [
      for (var index = 0; index < buttons.length; index++) ...[
        if (index > 0) const SizedBox(width: AppSpacing.sm),
        Expanded(child: buttons[index]),
      ],
    ],
  );
}
