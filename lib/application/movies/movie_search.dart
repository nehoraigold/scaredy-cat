import 'package:flutter/foundation.dart';

/// Whether movie search is open, and the title query that filters the Movies
/// list while it is.
class MovieSearch extends ChangeNotifier {
  bool _isOpen = false;
  String _query = '';

  bool get isOpen => _isOpen;
  String get query => _query;

  void open() {
    if (_isOpen) return;
    _isOpen = true;
    notifyListeners();
  }

  /// Closing clears the query, so the next search never starts filtered.
  void close() {
    if (!_isOpen && _query.isEmpty) return;
    _isOpen = false;
    _query = '';
    notifyListeners();
  }

  /// Ignored while closed, so a late keystroke can't filter a closed search.
  void updateQuery(String query) {
    if (!_isOpen || query == _query) return;
    _query = query;
    notifyListeners();
  }
}
