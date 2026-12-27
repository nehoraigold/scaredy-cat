import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/background_warning_check.dart';
import 'package:scaredy_cat/application/haptic_check_controller.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Confirms the movie, lets the user test vibration, and starts the timer
/// when the movie itself begins. Shows no scares, so it can't spoil any.
class ReadyScreen extends StatelessWidget {
  const ReadyScreen(this.movie, {super.key});

  final Movie movie;

  static const instruction =
      'Press Start when the movie itself begins, after the trailers and ads.';
  static const testLabel = 'Test vibration';
  static const startLabel = 'Start';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ScreenBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: SingleChildScrollView(child: _content(context))),
              const SizedBox(height: AppSpacing.stackGap),
              PrimaryActionButton(
                label: startLabel,
                glyph: AppGlyph.play,
                onPressed: () => _start(context),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.stackGap,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BackButton(onPressed: () => _popIfCurrent(context)),
        ),
        Text(movie.title, style: theme.textTheme.headlineSmall),
        Text(instruction, style: theme.textTheme.bodyLarge),
        const _HapticCheck(),
      ],
    );
  }

  void _start(BuildContext context) {
    if (!_isOnTop(context)) return;
    context.read<PlaybackController>().start();
    Navigator.of(context).pop();
  }

  void _popIfCurrent(BuildContext context) {
    if (_isOnTop(context)) Navigator.of(context).pop();
  }

  // Once Start or Back has popped this route, a second tap in the same frame
  // would otherwise pop the Movie screen too.
  static bool _isOnTop(BuildContext context) =>
      ModalRoute.isCurrentOf(context) ?? false;
}

class _HapticCheck extends StatelessWidget {
  const _HapticCheck();

  @override
  Widget build(BuildContext context) {
    final check = context.watch<HapticCheckController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HapticStatusCard(
          status: check.status,
          onFelt: check.confirmFelt,
          onNotFelt: check.reportNotFelt,
        ),
        const SizedBox(height: AppSpacing.stackGap),
        const _NotificationCheck(),
        SecondaryActionButton(
          label: ReadyScreen.testLabel,
          icon: Icons.vibration,
          onPressed: check.canTest ? check.testVibration : null,
        ),
      ],
    );
  }
}

class _NotificationCheck extends StatelessWidget {
  const _NotificationCheck();

  // Hidden, gap included, until the first check answers, so the card never
  // flickers, and on platforms without background warnings.
  @override
  Widget build(BuildContext context) {
    final check = context.watch<BackgroundWarningCheck>();
    final access = check.access;
    if (access == null || access == BackgroundWarningAccess.unsupported) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.stackGap),
      child: NotificationStatusCard(access: access, onTurnOn: check.request),
    );
  }
}
