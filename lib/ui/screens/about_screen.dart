import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/formatting/build_info/build_info_lines.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_screen_frame.dart';
import 'package:scaredy_cat/ui/theme/app_about_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The About screen Settings opens: the header, who made the app, the happy
/// cat, and which build is running. The build info sits at the bottom when
/// everything fits, and scrolls into view when it doesn't. It scrolls behind
/// the floating bottom bar and ends clear of it.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String heading = 'About';
  static const String body =
      'This app was created by Ori Gold after being dragged kicking and screaming to countless scary movies by his partner.';

  @override
  Widget build(BuildContext context) =>
      const NowPlayingScreenFrame(builder: _scrollView);

  static Widget _scrollView(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          // The header is its own sliver: the filled box below measures its
          // content's intrinsic height, which the header's title can't give.
          const SliverPadding(
            padding: _headerPadding,
            sliver: SliverToBoxAdapter(child: ScreenHeader(title: heading)),
          ),
          // The bottom padding goes inside the filled box: a sliver's own
          // trailing padding would sit below it, past the viewport.
          SliverPadding(
            padding: _sides,
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: scrollEndClearance(context)),
                child: _content(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _content(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: _bodyPadding,
        child: Text(
          body,
          style: AppAboutTypography.body.copyWith(
            color: AppLook.of(context).surface.aboutBody,
          ),
        ),
      ),
      const Center(
        child: ScaredyCatLogo(LogoExpression.happy, size: AppSizes.logoHero),
      ),
      const Spacer(),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.aboutBuildInfoTop),
        child: _buildInfo(context),
      ),
    ],
  );

  static Widget _buildInfo(BuildContext context) => Text(
    BuildInfoLines.of(context.watch<BuildInfo>()),
    textAlign: TextAlign.center,
    style: AppAboutTypography.buildInfo.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  static const _headerPadding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    AppSpacing.none,
  );

  static const _sides = EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge);

  static const _bodyPadding = EdgeInsets.fromLTRB(
    AppSpacing.headingInset,
    AppSpacing.aboutBodyTop,
    AppSpacing.headingInset,
    AppSpacing.aboutBodyBottom,
  );
}
