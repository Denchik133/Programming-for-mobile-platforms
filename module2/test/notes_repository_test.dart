import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:module2/models/note.dart';
import 'package:module2/repositories/notes_repository.dart';

void main() {
  late Directory temporaryDirectory;
  late NotesRepository repository;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'module2-notes-',
    );
    repository = NotesRepository(
      directoryProvider: () async => temporaryDirectory,
    );
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('returns an empty list when the JSON file is absent', () async {
    expect(await repository.load(), isEmpty);
  });

  test('creates a note and updates it by id', () async {
    final time = DateTime.utc(2026, 12, 17);
    await repository.save(
      Note(id: '1', title: 'Перша', body: 'Текст', updatedAt: time),
    );
    await repository.save(
      Note(id: '1', title: 'Оновлена', body: 'Новий текст', updatedAt: time),
    );

    final notes = await repository.load();
    expect(notes, hasLength(1));
    expect(notes.single.title, 'Оновлена');
    expect(notes.single.body, 'Новий текст');
  });

  test('deletes a note by id', () async {
    final time = DateTime.utc(2026, 12, 17);
    await repository.save(
      Note(id: '1', title: 'Перша', body: '', updatedAt: time),
    );
    await repository.save(
      Note(id: '2', title: 'Друга', body: '', updatedAt: time),
    );
    await repository.delete('1');

    expect((await repository.load()).map((note) => note.id), ['2']);
  });

  test('reports damaged JSON with a readable repository error', () async {
    final file = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}notes.json',
    );
    await file.writeAsString('{ damaged json');

    await expectLater(repository.load(), throwsA(isA<NotesFileException>()));
  });
}
