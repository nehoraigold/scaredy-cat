import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

/// The theme of whatever [look] is now, around [child].
class LookSwitch extends StatelessWidget {
  const LookSwitch({required this.look, required this.child, super.key});

  final ValueListenable<AppLook> look;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: look,
    builder: (_, look, child) => Theme(
      data: AppTheme.build(look: look),
      child: child!,
    ),
    child: child,
  );
}
