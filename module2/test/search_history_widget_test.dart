import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:module2/screens/search_history_screen.dart';
import 'package:module2/services/search_history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('submitted query appears in the search history', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final service = SearchHistoryService();

    await tester.pumpWidget(
      MaterialApp(home: SearchHistoryScreen(service: service)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('search-input')),
      'Flutter storage',
    );
    await tester.tap(find.byKey(const Key('add-query-button')));
    await tester.pumpAndSettle();

    expect(find.text('Flutter storage'), findsOneWidget);
  });
}
