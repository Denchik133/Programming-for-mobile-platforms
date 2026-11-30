import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';

void main() {
  group('NoteCard', () {
    testWidgets('truncates the preview after fifty characters', (tester) async {
      // Arrange
      final body = List<String>.filled(12, 'текст').join(' ');
      final note = sampleNote(body: body);
      await tester.pumpWidget(notesAppWith(notes: [note]));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('${body.substring(0, 50)}…'), findsOneWidget);
    });

    testWidgets('formats the note date as day month and year', (tester) async {
      // Arrange
      final note = sampleNote(createdAt: DateTime(2024, 2, 3));
      await tester.pumpWidget(notesAppWith(notes: [note]));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('03.02.2024'), findsOneWidget);
    });
  });
}
