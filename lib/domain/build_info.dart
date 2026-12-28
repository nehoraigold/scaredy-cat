/// Which build is running: its version, the commit it was built from and
/// when. Each field is null when the build didn't say, or said something
/// invalid.
final class BuildInfo {
  const BuildInfo({
    this.versionName,
    this.buildNumber,
    this.commit,
    this.builtAt,
  });

  static const BuildInfo unknown = BuildInfo();

  /// Such as "0.0.1".
  final String? versionName;

  /// Such as 1, from the "+1" after the version name.
  final int? buildNumber;

  /// 7 to 40 lowercase hex characters.
  final String? commit;

  /// Always in UTC.
  final DateTime? builtAt;

  @override
  bool operator ==(Object other) =>
      other is BuildInfo &&
      other.versionName == versionName &&
      other.buildNumber == buildNumber &&
      other.commit == commit &&
      other.builtAt == builtAt;

  @override
  int get hashCode => Object.hash(versionName, buildNumber, commit, builtAt);
}
