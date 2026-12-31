import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// Whether the viewer tapped "Not now" on Ready's offer to test background
/// warnings.
final class WarningTestOfferDismissal extends StoredChoice<bool> {
  WarningTestOfferDismissal(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'warning_test_offer_dismissed';

  bool _isDismissedThisRun = false;

  /// True once dismissed in this run, even if saving it failed.
  bool get isDismissed => _isDismissedThisRun || (choice ?? false);

  /// Hides the offer at once. A [PreferenceWriteFailure] is swallowed: the
  /// offer is a nudge, not a setting, so it stays hidden until the app
  /// restarts and nothing is reported.
  Future<void> dismiss() async {
    _isDismissedThisRun = true;
    try {
      await choose(value: true);
    } on PreferenceWriteFailure {
      return;
    }
  }
}
