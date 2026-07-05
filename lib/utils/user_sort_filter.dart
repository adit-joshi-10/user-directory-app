import '../models/user.dart';

/// Removes users with an empty website field, then returns the remaining
/// users sorted alphabetically (case-insensitive) by company name.
///
/// This is a pure function with no side effects, which makes it easy to
/// unit test independently of the API/UI layers.
List<User> sortAndFilterUsers(List<User> users) {
  final filtered = users.where((user) => user.website.trim().isNotEmpty).toList();

  filtered.sort(
    (a, b) => a.company.name.toLowerCase().compareTo(b.company.name.toLowerCase()),
  );

  return filtered;
}
