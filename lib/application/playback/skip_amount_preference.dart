import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';

/// How far one skip arrow moves the timer, for every movie. Each arrow has its
/// own subtype, because `provider` finds state holders by type.
abstract base class SkipAmountPreference extends StoredChoice<String> {
  SkipAmountPreference(super.store, {required super.key})
    : super(format: PreferenceFormat.text);

  static final _byName = SkipAmount.values.asNameMap();

  /// [SkipAmount.standard] with nothing saved, an unknown name saved, or a
  /// failed read.
  SkipAmount get amount => _byName[choice] ?? SkipAmount.standard;

  Future<void> chooseAmount(SkipAmount amount) => keep(amount.name);
}
