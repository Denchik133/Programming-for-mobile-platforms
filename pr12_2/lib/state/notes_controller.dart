import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesController extends ChangeNotifier {
  NotesController({Iterable<Note> initialNotes = const []})
    : _notes = [...initialNotes] {
    if (_notes.isNotEmpty) {
      _nextId =
          _notes.map((note) => note.id).reduce((a, b) => a > b ? a : b) + 1;
    }
  }

  final List<Note> _notes;
  int _nextId = 1;

  UnmodifiableListView<Note> get notes => UnmodifiableListView(_notes);

  Note addNote({required String title, required String body}) {
    final note = Note(
      id: _nextId++,
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    notifyListeners();
    return note;
  }

  void updateNote(
    Note original, {
    required String title,
    required String body,
  }) {
    final index = _notes.indexWhere((note) => note.id == original.id);
    if (index == -1) return;
    _notes[index] = original.copyWith(title: title.trim(), body: body.trim());
    notifyListeners();
  }

  void deleteNote(int noteId) {
    final oldLength = _notes.length;
    _notes.removeWhere((note) => note.id == noteId);
    if (_notes.length != oldLength) notifyListeners();
  }
}
