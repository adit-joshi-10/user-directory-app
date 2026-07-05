import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/view_state.dart';

class UserProvider with ChangeNotifier {
  final ApiService _apiService;

  UserProvider({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  List<User> _allUsers = [];
  List<User> _filteredUsers = [];
  ViewState _state = ViewState.loading;
  String _errorMessage = '';
  String _searchQuery = '';

  List<User> get users => _filteredUsers;
  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  Future<void> loadUsers() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      final fetched = await _apiService.fetchUsers();
      _allUsers = fetched;
      _applySearch();

      if (_allUsers.isEmpty) {
        _state = ViewState.empty;
      } else {
        _state = _filteredUsers.isEmpty ? ViewState.empty : ViewState.success;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _state = ViewState.error;
    }

    notifyListeners();
  }

  /// Pull-to-refresh calls this; kept separate from loadUsers so we could
  /// later add refresh-specific behavior (e.g. not showing full loading spinner).
  Future<void> refreshUsers() async {
    await loadUsers();
  }

  void search(String query) {
    _searchQuery = query;
    _applySearch();

    if (_allUsers.isEmpty) {
      _state = ViewState.empty;
    } else {
      _state = _filteredUsers.isEmpty ? ViewState.empty : ViewState.success;
    }
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.trim().isEmpty) {
      _filteredUsers = List.from(_allUsers);
      return;
    }

    final query = _searchQuery.trim().toLowerCase();

    _filteredUsers = _allUsers.where((user) {
      return _nameMatches(user.name, query) || _emailMatches(user.email, query);
    }).toList();
  }

  /// Matches if the query is the start of the full name, OR the start of
  /// any individual word within it (first name, last name, etc).
  /// Deliberately NOT `.contains()` — a substring match anywhere in the
  /// string (e.g. "ad" inside "Grady") produces results with no visible
  /// reason for the match, which just looks like a bug to the user.
  bool _nameMatches(String name, String query) {
    final lowerName = name.toLowerCase();
    if (lowerName.startsWith(query)) return true;

    final words = lowerName.split(RegExp(r'\s+'));
    return words.any((word) => word.startsWith(query));
  }

  /// Matches only against the local part of the email (before the `@`),
  /// and only from the start of it or of a segment within it — so a query
  /// never matches something buried in the domain (e.g. "biz") or
  /// mid-word in the local part.
  bool _emailMatches(String email, String query) {
    final lowerEmail = email.toLowerCase();
    final atIndex = lowerEmail.indexOf('@');
    final localPart = atIndex == -1 ? lowerEmail : lowerEmail.substring(0, atIndex);

    if (localPart.startsWith(query)) return true;

    // Local parts are often "first.last" or "first_last" — split on
    // common separators so "padberg" still matches "rey.padberg".
    final segments = localPart.split(RegExp(r'[._-]'));
    return segments.any((segment) => segment.startsWith(query));
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}