/// What kind of thing went wrong. The backend gets these names too, so
/// renaming one changes the request.
enum DiagnosticKind {
  error,

  /// A jump scare warning that may not have reached the viewer.
  warningFailure,
}
