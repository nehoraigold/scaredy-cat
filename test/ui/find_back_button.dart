import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';

/// The round glass back button at the top of a screen that starts with
/// `ScreenHeader`.
final Finder screenBackButton = find.descendant(
  of: find.byType(ScreenHeader),
  matching: find.byType(GlassIconButton),
);
