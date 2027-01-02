/// What a report is about. The backend gets these names too, so renaming one
/// changes the request.
enum DiagnosticKind {
  error,

  /// A jump scare warning that may not have reached the viewer.
  warningFailure,

  /// A crash that closed an earlier run of the app.
  crash,

  /// Something that happened to the timer.
  timer,

  /// A setting the viewer changed.
  setting,
}
