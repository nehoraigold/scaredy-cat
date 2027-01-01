/// The size limit of each piece of text in a diagnostic report.
abstract final class ReportText {
  static const maxLength = 200;

  static String limit(String text) =>
      text.length <= maxLength ? text : text.substring(0, maxLength);
}
