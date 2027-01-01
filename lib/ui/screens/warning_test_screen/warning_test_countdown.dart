import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_controller.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_layout.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_typography.dart';

/// Waiting: a ring that fills as the test comes due around the seconds
/// left, then what to do now. The ring and digit are never read out, so a
/// screen reader hears the words once instead of every second.
class WarningTestCountdown extends StatelessWidget {
  const WarningTestCountdown({required this.secondsLeft, super.key});

  final int secondsLeft;

  static const lockNow = 'Lock your phone now';
  static const arrivesSoon = 'A test warning arrives soon.';
  static final keepLocked =
      'Keep it locked for about ${WarningTestController.delay.inSeconds} '
      'seconds. Opening the app early stops the test.';

  double get _progress =>
      1 - secondsLeft / WarningTestController.delay.inSeconds;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    final colors = look.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppWarningTestLayout.waitingTop),
      child: Column(
        spacing: AppWarningTestLayout.waitingGap,
        children: [
          ExcludeSemantics(child: _ring(look)),
          Column(
            spacing: AppSpacing.statusDetailGap,
            children: [
              _centered(lockNow, AppTypography.statusTitle, colors.onSurface),
              _centered(
                arrivesSoon,
                AppWarningTestTypography.detail,
                look.surface.testDetail,
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppWarningTestLayout.waitingTextWidth,
            ),
            child: _centered(
              keepLocked,
              AppContentTypography.hint,
              colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // The digit scales down rather than spill out of the ring at large text.
  Widget _ring(AppLook look) => SizedBox.square(
    dimension: AppWarningTestLayout.ring,
    child: CustomPaint(
      painter: TimerRingPainter(
        progress: _progress,
        isImminent: false,
        look: look,
        geometry: RingGeometry.warningTest,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppWarningTestLayout.ringDigitInset),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$secondsLeft',
            style: AppTypography.countdown.copyWith(
              color: look.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    ),
  );

  static Widget _centered(String text, TextStyle style, Color color) => Text(
    text,
    textAlign: TextAlign.center,
    style: style.copyWith(color: color),
  );
}
