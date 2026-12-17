import 'package:flutter_test/flutter_test.dart';
import 'package:module2/services/search_history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late SearchHistoryService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    service = SearchHistoryService(
      preferencesProvider: () async => preferences,
    );
  });

  test('ignores blank queries', () async {
    await service.add('   ');

    expect(await service.getAll(), isEmpty);
  });

  test('moves a duplicate query to the beginning', () async {
    await service.add('first');
    await service.add('second');
    await service.add('first');

    expect(await service.getAll(), ['first', 'second']);
  });

  test('keeps at most ten queries', () async {
    for (var index = 1; index <= 11; index++) {
      await service.add('query $index');
    }

    final history = await service.getAll();
    expect(history, hasLength(10));
    expect(history.first, 'query 11');
    expect(history.last, 'query 2');
  });

  test('removes one query and clears the stored history', () async {
    await service.add('first');
    await service.add('second');
    await service.remove('first');
    expect(await service.getAll(), ['second']);

    await service.clear();
    expect(await service.getAll(), isEmpty);
  });
}
