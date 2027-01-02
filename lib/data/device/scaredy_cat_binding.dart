import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/data/device/animation_limit_binding.dart';

/// The app's Flutter binding. Only one binding can exist, so `main()` creates
/// it before anything else asks for the default one.
class ScaredyCatBinding extends WidgetsFlutterBinding
    with AnimationLimitBinding {}
