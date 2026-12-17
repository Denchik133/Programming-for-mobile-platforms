import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../services/user_cache.dart';

// Constructor parameters stay public while the stored dependencies stay private.
// ignore_for_file: prefer_initializing_formals

class UsersApiException implements Exception {
  const UsersApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UsersNetworkException implements Exception {
  const UsersNetworkException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UsersLoadResult {
  const UsersLoadResult({required this.users, required this.fromCache});

  final List<User> users;
  final bool fromCache;
}

class UsersRepository {
  UsersRepository({
    required http.Client client,
    required UserCache cache,
    Uri? endpoint,
  }) : _client = client,
       _cache = cache,
       _endpoint =
           endpoint ?? Uri.https('jsonplaceholder.typicode.com', '/users');

  static const Duration requestTimeout = Duration(seconds: 5);

  final http.Client _client;
  final UserCache _cache;
  final Uri _endpoint;

  Future<UsersLoadResult> loadUsers() async {
    try {
      final response = await _client.get(_endpoint).timeout(requestTimeout);
      if (response.statusCode != 200) {
        throw UsersApiException(
          'Сервер повернув статус ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Сервер повернув некоректний список.');
      }
      final users = decoded.map((entry) {
        if (entry is! Map) {
          throw const FormatException(
            'Дані користувача мають некоректний формат.',
          );
        }
        return User.fromJson(Map<String, dynamic>.from(entry));
      }).toList();

      await _cache.writeUsers(users);
      return UsersLoadResult(users: users, fromCache: false);
    } on UsersApiException {
      rethrow;
    } on FormatException {
      rethrow;
    } catch (error) {
      final cachedUsers = await _cache.readUsers();
      if (cachedUsers != null) {
        return UsersLoadResult(users: cachedUsers, fromCache: true);
      }
      throw UsersNetworkException(
        'Не вдалося отримати дані з мережі, а збереженого кешу немає. ${error.toString()}',
      );
    }
  }
}
