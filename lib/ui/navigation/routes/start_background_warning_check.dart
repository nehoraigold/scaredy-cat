import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/background_warning_check.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';

/// A route's own [BackgroundWarningCheck], already reading the permission,
/// as a provider's `create`. Each visit reads it again, so a permission
/// changed in the phone settings shows on the next visit.
BackgroundWarningCheck startBackgroundWarningCheck(BuildContext context) {
  final check = BackgroundWarningCheck(
    context.read<BackgroundWarningPermission>(),
  );
  unawaited(check.check());
  return check;
}
