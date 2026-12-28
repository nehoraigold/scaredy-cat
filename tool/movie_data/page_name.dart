/// The name of a wheresthejump.com page, such as `alien-1979`: the first path
/// segment. The page cache's file names and the owner's choices both use it.
extension PageName on Uri {
  String get pageName => pathSegments.firstOrNull ?? '$this';
}
