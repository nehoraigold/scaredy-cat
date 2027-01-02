import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/scaredy_cat_binding.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';

// No testWidgets here: it would create the test binding, and only one binding
// can exist.
void main() {
  test('#555 AC-21: ScaredyCatBinding is the one binding Flutter then uses, '
      'and it can lift the animation limit', () {
    final binding = ScaredyCatBinding();

    expect(WidgetsFlutterBinding.ensureInitialized(), same(binding));
    expect(binding, isA<PhoneAnimationLimit>());
  });
}
