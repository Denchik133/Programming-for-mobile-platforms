import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:module2/models/user.dart';
import 'package:module2/repositories/users_repository.dart';
import 'package:module2/services/user_cache.dart';

class MemoryUserCache implements UserCache {
  List<User>? users;

  @override
  Future<List<User>?> readUsers() async => users;

  @override
  Future<void> writeUsers(List<User> users) async {
    this.users = users;
  }
}

void main() {
  test('parses a successful response and saves it to cache', () async {
    final cache = MemoryUserCache();
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode([
          {
            'id': 1,
            'name': 'Ada Lovelace',
            'email': 'ada@example.com',
            'address': {
              'street': 'Main Street',
              'suite': 'Apt. 1',
              'city': 'London',
              'zipcode': '10000',
            },
          },
        ]),
        200,
      ),
    );
    final repository = UsersRepository(client: client, cache: cache);

    final result = await repository.loadUsers();

    expect(result.fromCache, isFalse);
    expect(result.users.single.name, 'Ada Lovelace');
    expect(result.users.single.address.city, 'London');
    expect(cache.users, hasLength(1));
  });

  test('reports a server response with status 500', () async {
    final client = MockClient((_) async => http.Response('Server error', 500));
    final repository = UsersRepository(
      client: client,
      cache: MemoryUserCache(),
    );

    await expectLater(
      repository.loadUsers(),
      throwsA(isA<UsersApiException>()),
    );
  });

  test('returns the last saved users when the network request fails', () async {
    final cachedUser = User(
      id: 7,
      name: 'Cached user',
      email: 'cached@example.com',
      address: const UserAddress(
        street: 'Cached Street',
        suite: '',
        city: 'Kyiv',
        zipcode: '',
      ),
    );
    final cache = MemoryUserCache()..users = [cachedUser];
    final client = MockClient(
      (_) async => throw http.ClientException('No internet connection'),
    );
    final repository = UsersRepository(client: client, cache: cache);

    final result = await repository.loadUsers();

    expect(result.fromCache, isTrue);
    expect(result.users.single.name, 'Cached user');
  });
}
