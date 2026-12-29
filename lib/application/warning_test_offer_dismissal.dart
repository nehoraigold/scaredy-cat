import 'package:scaredy_cat/application/preference_format.dart';
import 'package:scaredy_cat/application/stored_choice.dart';

/// Whether the viewer tapped "Not now" on Ready's offer to test background
/// warnings.
final class WarningTestOfferDismissal extends StoredChoice<bool> {
  WarningTestOfferDismissal(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'warning_test_offer_dismissed';

  bool get isDismissed => choice ?? false;

  Future<void> dismiss() => choose(value: true);
}
