import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';

void main() {
  group('NoteFormWidget', () {
    testWidgets('keeps Save disabled until the fields are valid', (
      tester,
    ) async {
      // Arrange
      await openAddNoteForm(tester);

      // Act
      final saveButton = tester.widget<FilledButton>(
        find.byKey(const Key('save-note-button')),
      );

      // Assert
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(saveButton.onPressed, isNull);
      expect(find.byIcon(Icons.save_outlined), findsOneWidget);
    });

    testWidgets('shows a validation message for an empty title', (
      tester,
    ) async {
      // Arrange
      await openAddNoteForm(tester);

      // Act
      await tester.enterText(find.byKey(const Key('note-title-field')), ' ');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Введіть заголовок.'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-note-button')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('requires at least ten characters in the body', (tester) async {
      // Arrange
      await openAddNoteForm(tester);

      // Act
      await tester.enterText(
        find.byKey(const Key('note-title-field')),
        'Назва',
      );
      await tester.enterText(
        find.byKey(const Key('note-body-field')),
        '123456789',
      );
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.text('Текст має містити щонайменше 10 символів.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-note-button')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('updates the body character counter while typing', (
      tester,
    ) async {
      // Arrange
      await openAddNoteForm(tester);

      // Act
      await tester.enterText(
        find.byKey(const Key('note-body-field')),
        'Привіт',
      );
      await tester.pump();

      // Assert
      expect(find.text('6 символів'), findsOneWidget);
    });

    testWidgets('enables Save when title and body satisfy validation', (
      tester,
    ) async {
      // Arrange
      await openAddNoteForm(tester);

      // Act
      await tester.enterText(
        find.byKey(const Key('note-title-field')),
        'Зустріч',
      );
      await tester.enterText(
        find.byKey(const Key('note-body-field')),
        'Підготувати матеріали.',
      );
      await tester.pump();

      // Assert
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-note-button')))
            .onPressed,
        isNotNull,
      );
      expect(find.text('Зберегти'), findsOneWidget);
    });
  });
}
