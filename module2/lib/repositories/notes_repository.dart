import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/note.dart';

typedef DocumentsDirectoryProvider = Future<Directory> Function();

class NotesFileException implements Exception {
  const NotesFileException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NotesRepository {
  NotesRepository({DocumentsDirectoryProvider? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  final DocumentsDirectoryProvider _directoryProvider;

  Future<File> get _notesFile async {
    final directory = await _directoryProvider();
    return File('${directory.path}${Platform.pathSeparator}notes.json');
  }

  Future<List<Note>> load() async {
    final file = await _notesFile;
    if (!await file.exists()) return <Note>[];

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) {
        throw const FormatException('Кореневе значення має бути списком.');
      }
      return decoded.map((entry) {
        if (entry is! Map) {
          throw const FormatException('Елемент списку не є об’єктом нотатки.');
        }
        return Note.fromJson(Map<String, dynamic>.from(entry));
      }).toList();
    } on NotesFileException {
      rethrow;
    } catch (error) {
      throw NotesFileException(
        'Не вдалося прочитати файл нотаток. Перевірте його JSON-формат. ${error.toString()}',
      );
    }
  }

  Future<void> save(Note note) async {
    final notes = await load();
    final index = notes.indexWhere((item) => item.id == note.id);
    if (index == -1) {
      notes.insert(0, note);
    } else {
      notes[index] = note;
    }
    await _write(notes);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    notes.removeWhere((note) => note.id == id);
    await _write(notes);
  }

  Future<void> _write(List<Note> notes) async {
    final file = await _notesFile;
    await file.writeAsString(
      jsonEncode(notes.map((note) => note.toJson()).toList()),
      flush: true,
    );
  }
}
