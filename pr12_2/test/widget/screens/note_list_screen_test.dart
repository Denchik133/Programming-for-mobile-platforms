import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pr12_2/widgets/note_form_widget.dart';

import '../../test_helpers.dart';

void main() {
  group('NoteListScreen', () {
    testWidgets('shows an empty state when no notes exist', (tester) async {
      // Arrange
      await tester.pumpWidget(notesAppWith());

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const Key('empty-state')), findsOneWidget);
      expect(find.text('Нотаток поки немає'), findsOneWidget);
      expect(find.byIcon(Icons.note_add_outlined), findsOneWidget);
      expect(find.byKey(const Key('note-list')), findsNothing);
    });

    testWidgets('shows each note as a ListTile with title and preview', (
      tester,
    ) async {
      // Arrange
      final note = sampleNote();
      await tester.pumpWidget(notesAppWith(notes: [note]));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text(note.title), findsOneWidget);
      expect(find.text(note.preview), findsOneWidget);
      expect(find.text(note.formattedDate), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('shows multiple notes in the list', (tester) async {
      // Arrange
      final notes = [sampleNote(id: 1), sampleNote(id: 2, title: 'Ідеї')];
      await tester.pumpWidget(notesAppWith(notes: notes));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(ListTile), findsNWidgets(2));
      expect(find.text('План на день'), findsOneWidget);
      expect(find.text('Ідеї'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('FAB opens the note form', (tester) async {
      // Arrange
      await tester.pumpWidget(notesAppWith());

      // Act
      await tester.tap(find.byKey(const Key('add-note-fab')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.save_outlined), findsOneWidget);
      expect(find.byType(NoteFormWidget), findsOneWidget);
      expect(find.text('Нова нотатка'), findsOneWidget);
    });

    testWidgets('long press opens Edit and Delete options', (tester) async {
      // Arrange
      await tester.pumpWidget(notesAppWith(notes: [sampleNote()]));

      // Act
      await tester.longPress(find.byKey(const ValueKey('note-card-7')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Дії з нотаткою'), findsOneWidget);
      expect(find.byKey(const Key('edit-note-action')), findsOneWidget);
      expect(find.byKey(const Key('delete-note-action')), findsOneWidget);
    });

    testWidgets('Edit option opens the form with existing values', (
      tester,
    ) async {
      // Arrange
      final note = sampleNote();
      await tester.pumpWidget(notesAppWith(notes: [note]));
      await tester.longPress(find.byKey(const ValueKey('note-card-7')));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const Key('edit-note-action')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(NoteFormWidget), findsOneWidget);
      expect(find.text('Редагувати нотатку'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('note-title-field')))
            .controller
            ?.text,
        note.title,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('note-body-field')))
            .controller
            ?.text,
        note.body,
      );
    });

    testWidgets('Delete option removes a note from the list', (tester) async {
      // Arrange
      await tester.pumpWidget(notesAppWith(notes: [sampleNote()]));
      await tester.longPress(find.byKey(const ValueKey('note-card-7')));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const Key('delete-note-action')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const Key('empty-state')), findsOneWidget);
      expect(find.text('План на день'), findsNothing);
    });

    testWidgets('swipe asks for confirmation and cancel keeps the note', (
      tester,
    ) async {
      // Arrange
      await tester.pumpWidget(notesAppWith(notes: [sampleNote()]));

      // Act
      await tester.drag(
        find.byKey(const ValueKey('note-card-7')),
        const Offset(700, 0),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.byKey(const Key('delete-confirmation-dialog')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('cancel-delete-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('note-card-7')), findsOneWidget);
      expect(find.text('План на день'), findsOneWidget);
    });

    testWidgets('confirms swipe deletion and shows the empty state', (
      tester,
    ) async {
      // Arrange
      await tester.pumpWidget(notesAppWith(notes: [sampleNote()]));

      // Act
      await tester.drag(
        find.byKey(const ValueKey('note-card-7')),
        const Offset(700, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete-button')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const Key('empty-state')), findsOneWidget);
      expect(find.byKey(const ValueKey('note-card-7')), findsNothing);
    });
  });
}
