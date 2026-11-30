import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pr12_2/main.dart';
import 'package:pr12_2/models/note.dart';
import 'package:pr12_2/state/notes_controller.dart';

Note sampleNote({
  int id = 7,
  String title = 'План на день',
  String body = 'Підготувати матеріали до практичної роботи.',
  DateTime? createdAt,
}) => Note(
  id: id,
  title: title,
  body: body,
  createdAt: createdAt ?? DateTime(2026, 11, 30),
);

NotesApp notesAppWith({Iterable<Note> notes = const []}) =>
    NotesApp(controller: NotesController(initialNotes: notes));

Future<void> openAddNoteForm(WidgetTester tester) async {
  await tester.pumpWidget(notesAppWith());
  await tester.tap(find.byKey(const Key('add-note-fab')));
  await tester.pumpAndSettle();
}

Future<void> openNoteActions(WidgetTester tester) async {
  await tester.longPress(find.byKey(const ValueKey('note-card-7')));
  await tester.pumpAndSettle();
}
