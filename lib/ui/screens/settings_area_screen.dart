import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/settings_section_view.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';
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
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ScreenBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [_content(context), const BottomFade()],
      ),
    ),
    // An area has no tab bar, so the now-playing bar sits where it would.
    bottomNavigationBar: const FloatingBottomBar(
      child: NowPlayingSlot(gapBelow: NowPlayingBar.noGap),
    ),
  );

  Widget _content(BuildContext context) {
    final bottom = AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: _padding.copyWith(bottom: bottom),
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
