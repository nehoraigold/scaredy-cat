import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/ready_checks.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// Ready's scrolling content: the header, the instruction and the checks.
/// It scrolls behind the floating Start and ends clear of it.
class ReadyLayout extends StatelessWidget {
  const ReadyLayout(this.movie, {super.key});

  final Movie movie;

  static const instruction =
      'Press Start when the movie itself begins, after the trailers and ads.';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: _padding.copyWith(bottom: scrollEndClearance(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: movie.title, sharedTag: movie),
            Padding(
              padding: _instructionPadding,
              child: Text(
                instruction,
                style: AppContentTypography.instruction.copyWith(
                  color: AppSurfaceColors.instruction,
                ),
              ),
            ),
            const ReadyChecks(),
          ],
        ),
      ),
    );
  }

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    0,
  );

  static const _instructionPadding = EdgeInsets.fromLTRB(
    AppSpacing.instructionInset,
    AppSpacing.instructionTop,
    AppSpacing.instructionInset,
    AppSpacing.instructionBottom,
  );
}
