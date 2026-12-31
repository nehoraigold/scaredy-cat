import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/formatting/build_info/build_info_lines.dart';
import 'package:scaredy_cat/ui/navigation/routes/about_route.dart';

/// The last card on Settings: one row, with the running version as its
/// summary, that opens About.
class AboutMenuCard extends StatelessWidget {
  const AboutMenuCard({super.key});

  static const String title = 'About';

  @override
  Widget build(BuildContext context) => SettingsSectionView(
    rows: [
      SettingsAreaRow(
        glyph: AppGlyph.about,
        title: title,
        summary: BuildInfoLines.versionName(context.watch<BuildInfo>()),
        onTap: () => AboutRoute.open(context),
      ),
    ],
  );
}
