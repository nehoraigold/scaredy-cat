import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings_section_view.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The Settings tab: one section per entry in [sections], or an empty state
/// when there are none. Each change saves at once, so there is no Save button.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.sections, super.key});

  final List<SettingsSection> sections;

  static const String heading = 'Settings';
  static const String emptyTitle = 'Nothing to adjust yet';
  static const String emptyDetail =
      'Settings will appear here as they are added.';

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: sections.isEmpty ? const _EmptySettings() : _SectionList(sections),
  );
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      SettingsScreen.heading,
      style: Theme.of(context).textTheme.headlineSmall,
    ),
  );
}

class _EmptySettings extends StatelessWidget {
  const _EmptySettings();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenEdge,
            AppSpacing.xl,
            AppSpacing.screenEdge,
            0,
          ),
          child: _Heading(),
        ),
        Expanded(
          child: StatusView(
            title: SettingsScreen.emptyTitle,
            detail: SettingsScreen.emptyDetail,
          ),
        ),
      ],
    ),
  );
}

class _SectionList extends StatelessWidget {
  const _SectionList(this.sections);

  final List<SettingsSection> sections;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.screenEdge,
      AppSpacing.xl,
      AppSpacing.screenEdge,
      AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Heading(),
        const SizedBox(height: AppSpacing.stackGap),
        const SettingsSaveErrorCard(),
        for (final (index, section) in sections.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.stackGap),
          SettingsSectionView(
            title: section.title,
            rows: [for (final buildRow in section.rows) buildRow(context)],
          ),
        ],
      ],
    ),
  );
}
