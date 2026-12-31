import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// A tab screen's large title, such as "Settings", heard as a header.
class TabTitle extends StatelessWidget {
  const TabTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppTypography.tabTitle.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}
