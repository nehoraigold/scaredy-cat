import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// A heading above a group of content, in sentence case as written.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: AppTypography.sectionHeading(Theme.of(context))),
  );
}
