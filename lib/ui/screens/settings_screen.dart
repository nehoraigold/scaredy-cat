import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings_section_view.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/components/tab_title.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The Settings tab: its title, then one section per entry in [sections], or
/// an empty state when there are none. Each change saves at once, so there
/// is no Save button. It scrolls behind the floating bottom bar and ends
/// clear of it.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.sections, super.key});

  final List<SettingsSection> sections;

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
    final bottom = AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: _titlePadding,
            sliver: SliverToBoxAdapter(child: TabTitle(heading)),
          ),
          const SliverPadding(
            padding: _sides,
            sliver: SliverToBoxAdapter(child: SettingsSaveErrorCard()),
          ),
          if (sections.isEmpty)
            _empty(bottom)
          else
            SliverPadding(
              padding: _sides.copyWith(bottom: bottom),
              sliver: SliverToBoxAdapter(child: _sections(context)),
            ),
        ],
      ),
    );
  }

  Widget _sections(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final section in sections)
        SettingsSectionView(
          title: section.title,
          rows: [for (final buildRow in section.rows) buildRow(context)],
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
