/// Reads one page of wheresthejump.com.
abstract interface class PageSource {
  Future<String> read(Uri url);
}
