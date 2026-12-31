import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/end_fade_mask.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer's `ScreenHeader` with the "…" menu over its end. The open
/// capsule floats over the title instead of taking its room, so opening and
/// closing it never moves anything.
class TimerHeader extends StatefulWidget {
  const TimerHeader({
    required this.title,
    required this.maxLines,
    this.maxTextScale = double.infinity,
    this.onEndMovie,
    super.key,
  });

  final String title;
  final int maxLines;

  /// How far the title grows with the user's text size.
  final double maxTextScale;

  /// Called when End movie is tapped. Null shows no menu (a finished movie).
  final VoidCallback? onEndMovie;

  /// The tap group of "<", the menu and the step picker, so a tap on one of
  /// them isn't consumed as a tap outside another.
  static const Object tapGroup = #timerTapGroup;

  @override
  State<TimerHeader> createState() => _TimerHeaderState();
}

class _TimerHeaderState extends State<TimerHeader>
    with SingleTickerProviderStateMixin {
  /// How far the open capsule reaches over the title's end.
  static const _maskInset =
      AppSizes.endMovieMenuWidth - AppSizes.backButton - AppSpacing.headerGap;

  late final _controller = AnimationController(vsync: this);
  late final _openness = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.standard,
  );
  var _isOpen = false;

  @override
  void didUpdateWidget(TimerHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onEndMovie == null) _animateTo(isOpen: false);
  }

  @override
  void dispose() {
    _openness.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _setOpen({required bool isOpen}) =>
      setState(() => _animateTo(isOpen: isOpen));

  void _animateTo({required bool isOpen}) {
    if (_isOpen == isOpen) return;
    _isOpen = isOpen;
    _controller.duration = AppMotion.duration(context, AppMotion.move);
    unawaited(isOpen ? _controller.forward() : _controller.reverse());
  }

  // "<" leaves in one tap even while a PopScope holds system Back to close the
  // open menu or step picker first.
  void _back() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isOpen,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _setOpen(isOpen: false);
    },
    child: Stack(
      alignment: AlignmentDirectional.topEnd,
      children: [
        _header(),
        FadeSwitcher(child: _menu()),
      ],
    ),
  );

  Widget _header() => ScreenHeader(
    title: widget.title,
    maxLines: widget.maxLines,
    trailing: widget.onEndMovie == null
        ? null
        : const SizedBox.square(dimension: AppSizes.backButton),
    onBack: _back,
    wrapBack: (back) => TapRegion(groupId: TimerHeader.tapGroup, child: back),
    wrapTitle: (title) => EndFadeMask(
      progress: _openness,
      inset: _maskInset,
      fadeWidth: AppSizes.menuTitleFade,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: widget.maxTextScale,
        child: title,
      ),
    ),
  );

  // The outside tap is consumed, so it only closes the menu. "<" is in the
  // group, so it isn't outside.
  Widget _menu() {
    final onEndMovie = widget.onEndMovie;
    if (onEndMovie == null) return const SizedBox.shrink();
    return TapRegion(
      groupId: TimerHeader.tapGroup,
      enabled: _isOpen,
      consumeOutsideTaps: true,
      onTapOutside: (_) => _setOpen(isOpen: false),
      child: EndMovieMenuButton(
        openness: _openness,
        isOpen: _isOpen,
        onOpen: () => _setOpen(isOpen: true),
        onEnd: onEndMovie,
        onClose: () => _setOpen(isOpen: false),
      ),
    );
  }
}
