import 'package:shared_preferences/shared_preferences.dart';

typedef PreferencesProvider = Future<SharedPreferences> Function();

class SearchHistoryService {
  SearchHistoryService({PreferencesProvider? preferencesProvider})
    : _preferencesProvider =
          preferencesProvider ?? SharedPreferences.getInstance;

  static const String _storageKey = 'search_history';
  static const int _maximumEntries = 10;

  final PreferencesProvider _preferencesProvider;

  Future<List<String>> getAll() async {
    final preferences = await _preferencesProvider();
    return preferences.getStringList(_storageKey) ?? <String>[];
  }

  Future<void> add(String query) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) return;

    final preferences = await _preferencesProvider();
    final history = preferences.getStringList(_storageKey) ?? <String>[];
    final updatedHistory = <String>[
      normalizedQuery,
      ...history.where((item) => item != normalizedQuery),
    ].take(_maximumEntries).toList();
    await preferences.setStringList(_storageKey, updatedHistory);
  }

  Future<void> remove(String query) async {
    final preferences = await _preferencesProvider();
    final history = preferences.getStringList(_storageKey) ?? <String>[];
    history.remove(query);
    await preferences.setStringList(_storageKey, history);
  }

  Future<void> clear() async {
    final preferences = await _preferencesProvider();
    await preferences.remove(_storageKey);
  }
}
