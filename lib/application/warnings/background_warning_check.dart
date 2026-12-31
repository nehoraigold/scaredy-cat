import 'package:flutter/foundation.dart';

import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';

/// One visit's look at background warnings: what the permission is,
/// and the viewer's request to turn them on.
class BackgroundWarningCheck extends ChangeNotifier {
  BackgroundWarningCheck(this._permission);

  final BackgroundWarningPermission _permission;
  BackgroundWarningAccess? _access;
  bool _isRequesting = false;
  bool _isDisposed = false;

  /// Null until the first check answers.
  BackgroundWarningAccess? get access => _access;

  Future<void> check() async => _show(await _permission.check());

  /// Taps while a request is running are ignored, so the prompt shows once.
  Future<void> request() async {
    if (_isRequesting) return;
    _isRequesting = true;
    final access = await _permission.request();
    _isRequesting = false;
    _show(access);
  }

  // The route can pop while a check or request is running.
  void _show(BackgroundWarningAccess access) {
    if (_isDisposed) return;
    _access = access;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
