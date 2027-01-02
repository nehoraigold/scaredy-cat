import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/animation_limit_binding.dart';

/// The test binding with the app's own animation limit, for tests of how long
/// animations really take while the phone removes them. Create it before the
/// file's first `testWidgets`. `AppHarness` then passes it to the app.
class AnimationLimitTestBinding extends AutomatedTestWidgetsFlutterBinding
    with AnimationLimitBinding {}
