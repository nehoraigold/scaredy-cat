import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

/// One area of Settings, such as Warnings: a row on the Settings menu that
/// opens a screen of its [sections].
final class SettingsArea {
  const SettingsArea({
    required this.title,
    required this.glyph,
    required this.sections,
    this.summary,
  });

  final String title;
  final AppGlyph glyph;
  final List<SettingsSection> sections;

  /// The menu row's second line, such as "3 s before · All scares". It may
  /// watch state holders, so the row follows their values. Null, or a null
  /// or empty result, shows no second line.
  final String? Function(BuildContext context)? summary;

  /// This area with [sections] in place of its own.
  SettingsArea withSections(List<SettingsSection> sections) => SettingsArea(
    title: title,
    glyph: glyph,
    sections: sections,
    summary: summary,
  );
}
