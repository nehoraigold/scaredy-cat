/// How long before each jump scare its warning comes.
enum WarningLeadTime {
  atScare(Duration.zero),
  threeSeconds(Duration(seconds: 3)),
  fiveSeconds(Duration(seconds: 5)),
  tenSeconds(Duration(seconds: 10));

  const WarningLeadTime(this.duration);

  final Duration duration;

  /// The owner chose 3 s, early enough to brace without a long wait.
  static const standard = threeSeconds;

  /// The choice whose duration is [seconds] whole seconds; null for null or
  /// any other value.
  static WarningLeadTime? fromSeconds(int? seconds) {
    for (final lead in values) {
      if (lead.duration.inSeconds == seconds) return lead;
    }
    return null;
  }
}
