import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

typedef UserCachePreferencesProvider = Future<SharedPreferences> Function();

abstract interface class UserCache {
  Future<List<User>?> readUsers();
  Future<void> writeUsers(List<User> users);
}

class PreferencesUserCache implements UserCache {
  PreferencesUserCache({UserCachePreferencesProvider? preferencesProvider})
    : _preferencesProvider =
          preferencesProvider ?? SharedPreferences.getInstance;

  static const String _storageKey = 'cached_users_json';
  final UserCachePreferencesProvider _preferencesProvider;

  @override
  Future<List<User>?> readUsers() async {
    final preferences = await _preferencesProvider();
    final content = preferences.getString(_storageKey);
    if (content == null) return null;
    try {
      final decoded = jsonDecode(content);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((entry) => User.fromJson(Map<String, dynamic>.from(entry)))
          .toList();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> writeUsers(List<User> users) async {
    final preferences = await _preferencesProvider();
    await preferences.setString(
      _storageKey,
      jsonEncode(users.map((user) => user.toJson()).toList()),
    );
  }
}
