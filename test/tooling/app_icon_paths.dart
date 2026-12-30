/// The app icon sources and the native files generated from them.
abstract final class AppIconPaths {
  static const source = 'tool/app_icon';
  static const config = '$source/flutter_launcher_icons.yaml';
  static const androidRes = 'android/app/src/main/res';
  static const iosIcons = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  static const densities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];
  static const webIcons = [
    'web/favicon.png',
    'web/icons/Icon-192.png',
    'web/icons/Icon-512.png',
    'web/icons/Icon-maskable-192.png',
    'web/icons/Icon-maskable-512.png',
  ];
  static const manifest = 'web/manifest.json';
}
