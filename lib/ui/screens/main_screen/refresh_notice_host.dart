import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/status/top_notice.dart';
import 'package:scaredy_cat/ui/formatting/movies/refresh_failure_notice_text.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Shows a refresh failure as a [TopNotice], once, only while the Movies tab
/// is on screen, for [AppMotion.noticeDuration], or until dismissed while a
/// screen reader is on.
class RefreshNoticeHost extends StatefulWidget {
  const RefreshNoticeHost({super.key});

  @override
  State<RefreshNoticeHost> createState() => _RefreshNoticeHostState();
}

class _RefreshNoticeHostState extends State<RefreshNoticeHost> {
  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.lg,
    AppSpacing.screenEdge,
    0,
  );

  MovieRefreshNotice? _shown;
  Timer? _timeout;

  // Runs again on each new notice, tab switch, route change and screen
  // reader change, so a pending notice shows the first time the tab is seen.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final notices = Provider.of<MovieRefreshNotices>(context);
    final isOnScreen =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    final notice = isOnScreen ? notices.take() : null;
    if (notice != null) _shown = notice;
    _restartTimeout(isNew: notice != null);
  }

  void _restartTimeout({required bool isNew}) {
    final staysUntilDismissed = MediaQuery.accessibleNavigationOf(context);
    if (staysUntilDismissed) _timeout?.cancel();
    if (staysUntilDismissed || !isNew) return;
    _timeout?.cancel();
    _timeout = Timer(AppMotion.noticeDuration, _dismiss);
  }

  void _dismiss() {
    _timeout?.cancel();
    if (mounted) setState(() => _shown = null);
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: _padding,
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, AppMotion.fade),
        transitionBuilder: (child, animation) => FadeRiseTransition(
          animation: animation,
          rise: -AppMotion.rise,
          child: child,
        ),
        child: _notice(),
      ),
    ),
  );

  Widget _notice() {
    final notice = _shown;
    if (notice == null) return const SizedBox.shrink();
    return TopNotice(
      key: ObjectKey(notice),
      text: refreshFailureNoticeText(
        notice,
        View.of(context).platformDispatcher.locale,
      ),
      onDismiss: _dismiss,
    );
  }
}
