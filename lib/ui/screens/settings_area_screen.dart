import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_screen_frame.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One Settings area: the header with its title, the save error card while
/// a save has failed, then one card per section. Each change saves at once,
/// so there is no Save button. It scrolls behind the floating bottom bar and
/// ends clear of it.
class SettingsAreaScreen extends StatelessWidget {
  const SettingsAreaScreen(this.area, {super.key});

  final SettingsArea area;

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    0,
  );

  @override
  Widget build(BuildContext context) =>
      NowPlayingScreenFrame.scrollAwareFade(builder: _content);

  Widget _content(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: _padding.copyWith(bottom: scrollEndClearance(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: area.title),
            const SettingsSaveErrorCard(),
            for (final section in area.sections)
              SettingsSectionView(
                title: section.title,
                rows: [for (final buildRow in section.rows) buildRow(context)],
              ),
          ],
        ),
      ),
    );
  }
}
