import 'package:flutter/material.dart';

import 'models/grade_entry.dart';
import 'models/student.dart';
import 'services/course_manager.dart';
import 'services/student_repository.dart';

void main() {
  final repository = InMemoryStudentRepository([
    Student(
      id: 1,
      name: 'Олена Коваль',
      grades: const [
        GradeEntry(courseId: 'Математика', score: 92),
        GradeEntry(courseId: 'Програмування', score: 86),
        GradeEntry(courseId: 'Англійська мова', score: 95),
      ],
    ),
    Student(
      id: 2,
      name: 'Андрій Мельник',
      grades: const [
        GradeEntry(courseId: 'Математика', score: 78),
        GradeEntry(courseId: 'Програмування', score: 88),
      ],
    ),
    Student(id: 3, name: 'Марія Бондар'),
  ]);

  runApp(GradeApp(manager: CourseManager(repository)));
}

class GradeApp extends StatelessWidget {
  const GradeApp({required this.manager, super.key});

  final CourseManager manager;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Система оцінювання',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F5D95)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F6FA),
    ),
    home: GradeDashboard(manager: manager),
  );
}

class GradeDashboard extends StatefulWidget {
  const GradeDashboard({required this.manager, super.key});

  final CourseManager manager;

  @override
  State<GradeDashboard> createState() => _GradeDashboardState();
}

class _GradeDashboardState extends State<GradeDashboard> {
  late Future<List<Student>> _students;

  @override
  void initState() {
    super.initState();
    _students = widget.manager.getTopStudents(100);
  }

  void _reload() {
    setState(() {
      _students = widget.manager.getTopStudents(100);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Система оцінювання'),
      actions: [
        IconButton(
          tooltip: 'Оновити список',
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<List<Student>>(
      future: _students,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Не вдалося завантажити студентів: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final students = snapshot.data!;
        if (students.isEmpty) {
          return const Center(child: Text('Список студентів порожній.'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Журнал оцінок',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Переглядайте середній бал, GPA та додавайте оцінки за курси.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (final student in students) _studentCard(student),
          ],
        );
      },
    ),
  );

  Widget _studentCard(Student student) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      title: Text(student.name),
      subtitle: Text(
        student.grades.isEmpty
            ? 'Оцінок поки немає'
            : 'Середній бал: ${student.averageGrade.toStringAsFixed(1)} · ${student.grades.length} оцінок',
      ),
      onTap: () => _showReport(student),
      trailing: IconButton(
        tooltip: 'Додати оцінку',
        onPressed: () => _addGrade(student),
        icon: const Icon(Icons.add_circle_outline),
      ),
    ),
  );

  Future<void> _addGrade(Student student) async {
    final entry = await showDialog<GradeEntry>(
      context: context,
      builder: (_) => const AddGradeDialog(),
    );
    if (entry == null || !mounted) return;
    try {
      await widget.manager.addGrade(student.id, entry.courseId, entry.score);
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Оцінку додано.')));
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _showReport(Student student) async {
    final report = await widget.manager.getStudentReport(student.id);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(report.student.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Середній бал: ${report.averageGrade.toStringAsFixed(1)}'),
            Text('GPA: ${report.gpa.toStringAsFixed(1)}'),
            Text('Літерна оцінка: ${report.letterGrade}'),
            Text(
              report.isPassing
                  ? 'Статус: зараховано'
                  : 'Статус: потрібно покращити',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрити'),
          ),
        ],
      ),
    );
  }
}

class AddGradeDialog extends StatefulWidget {
  const AddGradeDialog({super.key});

  @override
  State<AddGradeDialog> createState() => _AddGradeDialogState();
}

class _AddGradeDialogState extends State<AddGradeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _courseController = TextEditingController();
  final _scoreController = TextEditingController();

  @override
  void dispose() {
    _courseController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Нова оцінка'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _courseController,
            decoration: const InputDecoration(labelText: 'Назва курсу'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Вкажіть назву курсу.'
                : null,
          ),
          TextFormField(
            controller: _scoreController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Оцінка (0–100)'),
            validator: (value) {
              final score = int.tryParse(value ?? '');
              return score == null || score < 0 || score > 100
                  ? 'Введіть ціле число від 0 до 100.'
                  : null;
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Скасувати'),
      ),
      FilledButton(onPressed: _save, child: const Text('Зберегти')),
    ],
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      GradeEntry(
        courseId: _courseController.text.trim(),
        score: int.parse(_scoreController.text),
      ),
    );
  }
}
