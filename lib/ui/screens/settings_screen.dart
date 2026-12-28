import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/ui/components/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings_section_view.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/components/tab_title.dart';
import 'package:scaredy_cat/ui/navigation/settings_area_route.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The Settings tab: its title, then one card with a row per area of the
/// [SettingsMenu], each opening that area's screen, or an empty state when
/// there are none. It scrolls behind the floating bottom bar and ends clear
/// of it.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String heading = 'Settings';
  static const String emptyTitle = 'Nothing to adjust yet';
  static const String emptyDetail =
      'Settings will appear here as they are added.';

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
    final bottom = AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: _titlePadding,
            sliver: SliverToBoxAdapter(child: TabTitle(heading)),
          ),
          if (areas.isEmpty)
            _empty(bottom)
          else
            SliverPadding(
              padding: _sides.copyWith(bottom: bottom),
              sliver: SliverToBoxAdapter(child: _menu(context, areas)),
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

  Widget _empty(double bottom) => SliverFillRemaining(
    hasScrollBody: false,
    child: StatusView(
      alignment: Alignment.topCenter,
      padding: _sides.copyWith(top: AppSpacing.statusTop, bottom: bottom),
      title: emptyTitle,
      detail: emptyDetail,
    ),
  );
}
