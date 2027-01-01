const watchAppFolder = 'ios/ScaredyCatWatch';
const watchTestsFolder = 'ios/ScaredyCatWatchTests';

/// What the repository and the Mac have when the owner runs deploy.sh.
final class DeployScenario {
  const DeployScenario({
    this.mainFolders = const {},
    this.prFolders,
    this.uncommittedFolders = const {},
    this.sdkVersions = const {'iphoneos': '26.5', 'watchos': '26.5'},
    this.runtimes = const {'iOS 26.5', 'watchOS 26.5'},
  });

  /// The folders that the latest `main` adds to the app.
  final Set<String> mainFolders;

  /// The folders that the PR adds. Null deploys `main` instead of a PR.
  final Set<String>? prFolders;

  /// The folders that only the owner's checkout has.
  final Set<String> uncommittedFolders;

  /// The version of each SDK in Xcode. `xcrun` fails for one that isn't here.
  final Map<String, String> sdkVersions;

  /// The simulator runtimes that are installed and mounted.
  final Set<String> runtimes;
}
