import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tag.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_names.dart';
import 'package:scaredy_cat/ui/theme/app_content_label_layout.dart';

/// Every content label of a movie, for when they don't all fit on its page.
class ContentLabelSheet extends StatelessWidget {
  const ContentLabelSheet(this.names, {super.key});

  final List<String> names;

  static const heading = 'This movie contains';
  static const closeLabel = 'Close';

  static Future<void> show(BuildContext context, List<String> names) =>
      SheetShell.show<void>(context, sheet: ContentLabelSheet(names));

  @override
  Widget build(BuildContext context) => SheetShell(
    heading: heading,
    body: Semantics(
      container: true,
      label: ContentLabelNames.spoken(names),
      excludeSemantics: true,
      child: Wrap(
        spacing: AppContentLabelLayout.gap,
        runSpacing: AppContentLabelLayout.gap,
        children: [for (final name in names) ContentLabelTag(name)],
      ),
    ),
    actions: [
      SecondaryActionButton(
        label: closeLabel,
        onPressed: () => SheetShell.close<void>(context),
      ),
    ],
  );
}
