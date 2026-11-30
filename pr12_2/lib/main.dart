import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/note_list_screen.dart';
import 'state/notes_controller.dart';

void main() => runApp(const NotesApp());

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, this.controller});

  final NotesController? controller;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<NotesController>(
    create: (_) => controller ?? NotesController(),
    child: MaterialApp(
      title: 'Нотатки',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF426B5A)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7F3),
      ),
      home: const NoteListScreen(),
    ),
  );
}
