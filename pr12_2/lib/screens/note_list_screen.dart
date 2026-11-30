import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../state/notes_controller.dart';
import '../widgets/note_card.dart';
import '../widgets/note_form_widget.dart';

class NoteListScreen extends StatelessWidget {
  const NoteListScreen({super.key});

  Future<void> _openForm(BuildContext context, {Note? note}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => NoteFormWidget(note: note)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Мої нотатки'),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: Text(
              '${context.watch<NotesController>().notes.length}',
              key: const Key('notes-count'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ],
    ),
    body: Consumer<NotesController>(
      builder: (context, controller, _) {
        if (controller.notes.isEmpty) return const EmptyState();
        return ListView.separated(
          key: const Key('note-list'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: controller.notes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final note = controller.notes[index];
            return NoteCard(
              note: note,
              onEdit: () => _openForm(context, note: note),
              onDelete: () =>
                  context.read<NotesController>().deleteNote(note.id),
            );
          },
        );
      },
    ),
    floatingActionButton: FloatingActionButton.extended(
      key: const Key('add-note-fab'),
      onPressed: () => _openForm(context),
      tooltip: 'Створити нотатку',
      icon: const Icon(Icons.add),
      label: const Text('Нова нотатка'),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) => Center(
    key: const Key('empty-state'),
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.note_add_outlined,
            key: const Key('empty-state-icon'),
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Нотаток поки немає',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text('Натисніть «Нова нотатка», щоб створити першу.'),
        ],
      ),
    ),
  );
}
