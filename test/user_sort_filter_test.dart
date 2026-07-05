import 'package:flutter_test/flutter_test.dart';
import 'package:user_directory_app/models/user.dart';
import 'package:user_directory_app/utils/user_sort_filter.dart';

User _buildUser({
  required int id,
  required String companyName,
  String website = 'example.com',
}) {
  return User(
    id: id,
    name: 'User $id',
    username: 'user$id',
    email: 'user$id@example.com',
    phone: '000-000-0000',
    website: website,
    address: Address(
      street: 'Street',
      suite: 'Suite',
      city: 'City',
      zipcode: '00000',
      geo: Geo(lat: '0', lng: '0'),
    ),
    company: Company(name: companyName, catchPhrase: '', bs: ''),
  );
}

void main() {
  group('sortAndFilterUsers', () {
    test('removes users with an empty website field', () {
      final users = [
        _buildUser(id: 1, companyName: 'Zed Corp', website: ''),
        _buildUser(id: 2, companyName: 'Acme Corp', website: 'acme.com'),
      ];

      final result = sortAndFilterUsers(users);

      expect(result.length, 1);
      expect(result.first.company.name, 'Acme Corp');
    });

    test('sorts remaining users alphabetically by company name', () {
      final users = [
        _buildUser(id: 1, companyName: 'Zebra Inc'),
        _buildUser(id: 2, companyName: 'Acme Corp'),
        _buildUser(id: 3, companyName: 'Mango LLC'),
      ];

      final result = sortAndFilterUsers(users);

      expect(result.map((u) => u.company.name).toList(), [
        'Acme Corp',
        'Mango LLC',
        'Zebra Inc',
      ]);
    });

    test('sort is case-insensitive', () {
      final users = [
        _buildUser(id: 1, companyName: 'zebra inc'),
        _buildUser(id: 2, companyName: 'Acme Corp'),
      ];

      final result = sortAndFilterUsers(users);

      expect(result.first.company.name, 'Acme Corp');
    });

    test('returns an empty list when input is empty', () {
      expect(sortAndFilterUsers([]), isEmpty);
    });

    test('returns an empty list when all websites are empty', () {
      final users = [
        _buildUser(id: 1, companyName: 'Acme Corp', website: ''),
        _buildUser(id: 2, companyName: 'Beta LLC', website: '   '),
      ];

      expect(sortAndFilterUsers(users), isEmpty);
    });

    test('does not mutate the original list', () {
      final users = [
        _buildUser(id: 1, companyName: 'Zebra Inc'),
        _buildUser(id: 2, companyName: 'Acme Corp'),
      ];
      final originalOrder = users.map((u) => u.id).toList();

      sortAndFilterUsers(users);

      expect(users.map((u) => u.id).toList(), originalOrder);
    });
  });
}
