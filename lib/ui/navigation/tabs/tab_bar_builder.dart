import 'package:material_ui/material_ui.dart';

/// Builds the tab bar. Its tabs are laid out [contentWidth] wide, or as wide
/// as the bar when null, and the bar clips what doesn't fit.
typedef TabBarBuilder = Widget Function({double? contentWidth});
