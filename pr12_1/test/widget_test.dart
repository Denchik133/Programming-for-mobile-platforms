import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pr12_1/main.dart';
import 'package:pr12_1/models/grade_entry.dart';
import 'package:pr12_1/models/student.dart';
import 'package:pr12_1/services/course_manager.dart';
import 'package:pr12_1/services/student_repository.dart';

void main() {
  testWidgets('shows sample students and their average grades', (tester) async {
    // Arrange
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    // Act
    final title = find.text('Система оцінювання');

    // Assert
    expect(title, findsOneWidget);
    expect(find.text('Олена Коваль'), findsOneWidget);
    expect(find.text('Середній бал: 91.0 · 3 оцінок'), findsOneWidget);
    expect(find.byTooltip('Додати оцінку'), findsNWidgets(3));
  });

  testWidgets('adds a grade and refreshes the student average', (tester) async {
    // Arrange
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byTooltip('Додати оцінку').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Physics');
    await tester.enterText(find.byType(TextFormField).last, '100');
    await tester.tap(find.text('Зберегти'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('· 4 оцінок'), findsOneWidget);
    expect(find.text('Оцінку додано.'), findsOneWidget);
  });

  testWidgets('opens a student report with GPA and letter grade', (
    tester,
  ) async {
    // Arrange
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('Олена Коваль'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('GPA: 4.0'), findsOneWidget);
    expect(find.text('Літерна оцінка: A'), findsOneWidget);
    expect(find.text('Статус: зараховано'), findsOneWidget);
  });
}

GradeApp _buildApp() {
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
  return GradeApp(manager: CourseManager(repository));
}
