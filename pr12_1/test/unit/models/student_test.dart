import 'package:flutter_test/flutter_test.dart';
import 'package:pr12_1/models/grade_entry.dart';
import 'package:pr12_1/models/student.dart';

void main() {
  group('Student model', () {
    test('fromJson reads student fields and grades', () {
      // Arrange
      final json = {
        'id': 4,
        'name': 'Ірина Савчук',
        'grades': [
          {'courseId': 'math', 'score': 90},
          {'courseId': 'dart', 'score': 80},
        ],
      };

      // Act
      final student = Student.fromJson(json);

      // Assert
      expect(student.id, 4);
      expect(student.name, 'Ірина Савчук');
      expect(student.grades, [
        const GradeEntry(courseId: 'math', score: 90),
        const GradeEntry(courseId: 'dart', score: 80),
      ]);
    });

    test('toJson writes nested grades and computed average', () {
      // Arrange
      final student = Student(
        id: 2,
        name: 'Олег',
        grades: const [
          GradeEntry(courseId: 'math', score: 80),
          GradeEntry(courseId: 'dart', score: 100),
        ],
      );

      // Act
      final json = student.toJson();

      // Assert
      expect(json['id'], 2);
      expect(json['name'], 'Олег');
      expect(json['averageGrade'], 90);
      expect(json['grades'], [
        {'courseId': 'math', 'score': 80},
        {'courseId': 'dart', 'score': 100},
      ]);
    });

    test('fromJson accepts a student with no grades', () {
      // Arrange
      final json = {'id': 1, 'name': 'Олена'};

      // Act
      final student = Student.fromJson(json);

      // Assert
      expect(student.grades, isEmpty);
      expect(student.averageGrade, 0);
    });

    test('averageGrade calculates the arithmetic mean', () {
      // Arrange
      final student = Student(
        id: 1,
        name: 'Олена',
        grades: const [
          GradeEntry(courseId: 'a', score: 70),
          GradeEntry(courseId: 'b', score: 80),
          GradeEntry(courseId: 'c', score: 90),
        ],
      );

      // Act
      final average = student.averageGrade;

      // Assert
      expect(average, 80);
    });

    test('averageGrade is zero when no grades exist', () {
      // Arrange
      final student = Student(id: 3, name: 'Марія');

      // Act
      final average = student.averageGrade;

      // Assert
      expect(average, 0);
    });

    test('copyWith changes the name and preserves other fields', () {
      // Arrange
      final student = Student(
        id: 5,
        name: 'До змін',
        grades: const [GradeEntry(courseId: 'history', score: 88)],
      );

      // Act
      final changed = student.copyWith(name: 'Після змін');

      // Assert
      expect(changed.id, 5);
      expect(changed.name, 'Після змін');
      expect(changed.grades, student.grades);
    });

    test('copyWith replaces grades and updates the average', () {
      // Arrange
      final student = Student(
        id: 5,
        name: 'Олена',
        grades: const [GradeEntry(courseId: 'history', score: 60)],
      );

      // Act
      final changed = student.copyWith(
        grades: const [
          GradeEntry(courseId: 'history', score: 60),
          GradeEntry(courseId: 'math', score: 100),
        ],
      );

      // Assert
      expect(changed.averageGrade, 80);
      expect(student.averageGrade, 60);
    });

    test('equal students have matching equality and hash codes', () {
      // Arrange
      final first = Student(
        id: 8,
        name: 'Дмитро',
        grades: const [GradeEntry(courseId: 'biology', score: 75)],
      );
      final second = Student(
        id: 8,
        name: 'Дмитро',
        grades: const [GradeEntry(courseId: 'biology', score: 75)],
      );

      // Act
      final areEqual = first == second;

      // Assert
      expect(areEqual, isTrue);
      expect(first.hashCode, second.hashCode);
    });

    test('students with different IDs are not equal', () {
      // Arrange
      final first = Student(id: 1, name: 'А');
      final second = Student(id: 2, name: 'А');

      // Act
      final areEqual = first == second;

      // Assert
      expect(areEqual, isFalse);
    });

    test('grades list cannot be changed through the model', () {
      // Arrange
      final student = Student(
        id: 1,
        name: 'Олена',
        grades: const [GradeEntry(courseId: 'math', score: 90)],
      );

      // Act
      void mutateGrades() =>
          student.grades.add(const GradeEntry(courseId: 'dart', score: 90));

      // Assert
      expect(mutateGrades, throwsUnsupportedError);
    });
  });
}
