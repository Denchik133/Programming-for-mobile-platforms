import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pr12_2/main.dart';
import 'package:pr12_2/widgets/note_form_widget.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('create, edit, and delete a note from the full app flow', (
    tester,
  ) async {
    // Arrange
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();
    expect(find.text('Нотаток поки немає'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('notes-count'))).data, '0');

    // Act: create a note.
    await tester.tap(find.byKey(const Key('add-note-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note-title-field')),
      'Перша назва',
    );
    await tester.enterText(
      find.byKey(const Key('note-body-field')),
      'Початковий текст для повного сценарію.',
    );
    await tester.pump();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('note-title-field')))
          .controller
          ?.text,
      'Перша назва',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('note-body-field')))
          .controller
          ?.text,
      'Початковий текст для повного сценарію.',
    );
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('save-note-button')))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(const Key('save-note-button')));
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    // Assert: the new note appears in the list.
    expect(find.byType(NoteFormWidget), findsNothing);
    expect(find.text('Перша назва'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('notes-count'))).data, '1');

    // Act: edit the note through its long-press menu.
    await tester.longPress(find.byKey(const ValueKey('note-card-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-note-action')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note-title-field')),
      'Оновлена назва',
    );
    await tester.enterText(
      find.byKey(const Key('note-body-field')),
      'Оновлений текст після редагування нотатки.',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('save-note-button')));
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    // Assert: the edited values are visible.
    expect(find.text('Оновлена назва'), findsOneWidget);
    expect(
      find.text('Оновлений текст після редагування нотатки.'),
      findsOneWidget,
    );

    // Act: swipe the edited note and confirm deletion.
    await tester.drag(
      find.byKey(const ValueKey('note-card-1')),
      const Offset(700, 0),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete-confirmation-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete-button')));
    await tester.pumpAndSettle();

    // Assert: the app returns to its empty state.
    expect(find.text('Нотаток поки немає'), findsOneWidget);
    expect(find.text('Оновлена назва'), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('notes-count'))).data, '0');
  });
}
