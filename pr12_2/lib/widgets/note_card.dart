import 'package:flutter/material.dart';

import '../models/note.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    required this.note,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey('note-card-${note.id}'),
    direction: DismissDirection.startToEnd,
    background: Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.delete_outline,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    ),
    confirmDismiss: (_) => _confirmSwipeDelete(context),
    onDismissed: (_) => onDelete(),
    child: Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        key: ValueKey('note-tile-${note.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            note.preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Text(
          note.formattedDate,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        onLongPress: () => _showActions(context),
      ),
    ),
  );

  Future<void> _showActions(BuildContext context) async {
    final action = await showDialog<_NoteAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Дії з нотаткою'),
        actions: [
          TextButton(
            key: const Key('edit-note-action'),
            onPressed: () => Navigator.pop(dialogContext, _NoteAction.edit),
            child: const Text('Редагувати'),
          ),
          TextButton(
            key: const Key('delete-note-action'),
            onPressed: () => Navigator.pop(dialogContext, _NoteAction.delete),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (action == _NoteAction.edit) onEdit();
    if (action == _NoteAction.delete) onDelete();
  }

  Future<bool?> _confirmSwipeDelete(BuildContext context) => showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('delete-confirmation-dialog'),
      title: const Text('Видалити нотатку?'),
      content: const Text('Цю дію не можна скасувати.'),
      actions: [
        TextButton(
          key: const Key('cancel-delete-button'),
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          key: const Key('confirm-delete-button'),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Видалити'),
        ),
      ],
    ),
  );
}

enum _NoteAction { edit, delete }
