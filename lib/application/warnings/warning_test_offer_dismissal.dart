import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';

/// Whether the viewer tapped "Not now" on the Movie page's offer to test
/// background warnings.
final class WarningTestOfferDismissal extends StoredChoice<bool> {
  WarningTestOfferDismissal(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'warning_test_offer_dismissed';

  /// True once dismissed in this run, even if saving it failed.
  bool get isDismissed => choice ?? false;

  /// Hides the offer at once, and until the app restarts when saving fails:
  /// the offer is a nudge, not a setting.
  Future<void> dismiss() => keep(true);
}
