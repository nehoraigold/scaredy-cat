// Ratchet: raise this to the new floor in any PR that raises coverage. Never
// lower it without the owner's approval (`needs-human`).
const int minimumLineCoveragePercent = 99;

// Paths relative to `lib/`. Only generated code belongs here, with the reason
// in the PR that adds it.
const List<String> excludedFromCoverage = <String>[];

// Generated before `flutter test --coverage` and gitignored, so no PR edits a
// shared list of lib/ files (why: #126).
const String coverageImportsPath = 'test/generated/coverage_imports_test.dart';
