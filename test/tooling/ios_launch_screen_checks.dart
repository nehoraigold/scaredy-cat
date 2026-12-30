import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'native_color.dart';
import 'splash_checks.dart';

/// Checks on the generated iOS launch screen. Each takes the file's text and
/// returns its problems, so a test can also feed it broken input (why: #374).
abstract final class IosLaunchScreenChecks {
  static const _edges = {'top', 'bottom', 'leading', 'trailing'};

  /// A `LaunchScreen.storyboard` with a [background] view, a full-bleed
  /// `LaunchBackground` image, and the `LaunchImage` cat centered, not scaled.
  static List<String> storyboardProblems(String xml, Color background) => [
    if (_backgroundColor(xml) != NativeColor.rgb(background))
      'the view backgroundColor is not ${NativeColor.hex(background)}',
    if (!_pinnedEdges(xml, 'LaunchBackground').containsAll(_edges))
      'LaunchBackground does not fill the view',
    if (!RegExp(r'contentMode="center" image="LaunchImage"').hasMatch(xml))
      'LaunchImage is not centered',
    ...SplashChecks.whiteIn(xml),
  ];

  /// An image set `Contents.json` that lists an existing file at 1x, 2x and
  /// 3x.
  static List<String> imageSetProblems(
    String contentsJson,
    bool Function(String fileName) exists,
  ) {
    final contents = jsonDecode(contentsJson) as Map<String, Object?>;
    final images = (contents['images']! as List<Object?>)
        .cast<Map<String, Object?>>();
    return [
      for (final scale in ['1x', '2x', '3x'])
        if (!images.any(
          (image) =>
              image['scale'] == scale &&
              image['filename'] is String &&
              exists(image['filename']! as String),
        ))
          'no $scale image',
    ];
  }

  /// The root view's `backgroundColor` as 0xRRGGBB, or null.
  static int? _backgroundColor(String xml) {
    final match = RegExp(
      r'<color key="backgroundColor" red="([\d.]+)" green="([\d.]+)" '
      r'blue="([\d.]+)"',
    ).firstMatch(xml);
    if (match == null) return null;
    final channels = [
      for (var group = 1; group <= 3; group++)
        (double.parse(match.group(group)!) * 255).round(),
    ];
    return channels[0] << 16 | channels[1] << 8 | channels[2];
  }

  /// The edges that the image view showing [image] shares with the root
  /// view, the only other item its constraints can name.
  static Set<String> _pinnedEdges(String xml, String image) {
    final imageId = RegExp('image="$image"[^>]*id="([^"]+)"')
        .firstMatch(xml)
        ?.group(1);
    if (imageId == null) return {};
    final sameEdge = RegExp(
      r'firstAttribute="(\w+)"[^>]*secondAttribute="(\w+)"',
    );
    return {
      for (final line in LineSplitter.split(xml))
        if (line.contains('<constraint ') && line.contains('"$imageId"'))
          if (sameEdge.firstMatch(line) case final edge?
              when edge.group(1) == edge.group(2))
            edge.group(1)!,
    };
  }
}
