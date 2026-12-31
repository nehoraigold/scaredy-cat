import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/ui/components/screen_parts/tab_title.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/navigation/routes/settings_area_route.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The Settings tab: its title, then one card with a row per area of the
/// [SettingsMenu], each opening that area's screen, then the About card.
/// It scrolls behind the floating bottom bar and ends clear of it.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String heading = 'Settings';

  static const _sides = EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge);

  static const _titlePadding = EdgeInsetsDirectional.fromSTEB(
    AppSpacing.screenEdge + AppSpacing.headingInset,
    AppSpacing.headerTop + AppSpacing.settingsTitleTop,
    AppSpacing.screenEdge,
    0,
  );

  @override
  Widget build(BuildContext context) {
    final areas = context.read<SettingsMenu>().areas;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: _titlePadding,
            sliver: SliverToBoxAdapter(child: TabTitle(heading)),
          ),
          SliverPadding(
            padding: _sides.copyWith(bottom: scrollEndClearance(context)),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (areas.isNotEmpty) _menu(context, areas),
                  const AboutMenuCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Each summary is read here, in the screen, so a summary that watches its
  // setting's holder rebuilds the menu when that setting changes.
  Widget _menu(BuildContext context, List<SettingsArea> areas) =>
      SettingsSectionView(
        rows: [
          for (final area in areas)
            SettingsAreaRow(
              glyph: area.glyph,
              title: area.title,
              summary: area.summary?.call(context),
              onTap: () => SettingsAreaRoute.open(context, area),
            ),
        ],
      );
}
