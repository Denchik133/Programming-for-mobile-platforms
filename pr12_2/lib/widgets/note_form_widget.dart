import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../state/notes_controller.dart';

class NoteFormWidget extends StatefulWidget {
  const NoteFormWidget({super.key, this.note});

  final Note? note;

  @override
  State<NoteFormWidget> createState() => _NoteFormWidgetState();
}

class _NoteFormWidgetState extends State<NoteFormWidget> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  bool get _isValid =>
      _titleController.text.trim().isNotEmpty &&
      _bodyController.text.trim().length >= 10;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.note == null ? 'Нова нотатка' : 'Редагувати нотатку'),
    ),
    body: Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            key: const Key('note-title-field'),
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Заголовок',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.title),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Введіть заголовок.'
                : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('note-body-field'),
            controller: _bodyController,
            minLines: 6,
            maxLines: 12,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Текст нотатки',
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.notes),
              counter: Text(
                '${_bodyController.text.length} символів',
                key: const Key('note-body-counter'),
              ),
            ),
            validator: (value) => (value ?? '').trim().length < 10
                ? 'Текст має містити щонайменше 10 символів.'
                : null,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton.icon(
          key: const Key('save-note-button'),
          onPressed: _isValid ? _save : null,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Зберегти'),
        ),
      ),
    ),
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<NotesController>();
    final existing = widget.note;
    if (existing == null) {
      controller.addNote(
        title: _titleController.text,
        body: _bodyController.text,
      );
    } else {
      controller.updateNote(
        existing,
        title: _titleController.text,
        body: _bodyController.text,
      );
    }
    Navigator.of(context).pop();
  }
}
