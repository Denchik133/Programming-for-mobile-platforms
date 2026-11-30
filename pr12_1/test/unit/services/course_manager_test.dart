import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pr12_1/models/grade_entry.dart';
import 'package:pr12_1/models/student.dart';
import 'package:pr12_1/services/course_manager.dart';
import 'package:pr12_1/services/student_repository.dart';

class MockStudentRepository extends Mock implements StudentRepository {}

class FakeStudent extends Fake implements Student {}

void main() {
  setUpAll(() => registerFallbackValue(FakeStudent()));

  group('CourseManager.addGrade', () {
    late MockStudentRepository repository;
    late CourseManager manager;

    setUp(() {
      repository = MockStudentRepository();
      manager = CourseManager(repository);
    });

    test('adds a grade and saves the changed student', () async {
      // Arrange
      final student = Student(id: 7, name: 'Наталія');
      when(() => repository.findStudentById(7))
          .thenAnswer((_) async => student);
      when(() => repository.saveStudent(any())).thenAnswer((_) async {});

      // Act
      final result = await manager.addGrade(7, 'math', 91);

      // Assert
      expect(result.grades, const [GradeEntry(courseId: 'math', score: 91)]);
      expect(result.averageGrade, 91);
      final saved = verify(() => repository.saveStudent(captureAny()))
          .captured
          .single;
      expect(saved, result);
    });

    test('trims whitespace from the course ID before saving', () async {
      // Arrange
      final student = Student(id: 2, name: 'Олена');
      when(() => repository.findStudentById(2))
          .thenAnswer((_) async => student);
      when(() => repository.saveStudent(any())).thenAnswer((_) async {});

      // Act
      final result = await manager.addGrade(2, '  biology  ', 75);

      // Assert
      expect(result.grades.single.courseId, 'biology');
    });

    test('looks up the student once and saves once', () async {
      // Arrange
      when(() => repository.findStudentById(3))
          .thenAnswer((_) async => Student(id: 3, name: 'Андрій'));
      when(() => repository.saveStudent(any())).thenAnswer((_) async {});

      // Act
      await manager.addGrade(3, 'history', 80);

      // Assert
      verify(() => repository.findStudentById(3)).called(1);
      verify(() => repository.saveStudent(any())).called(1);
    });

    test(
      'throws StudentNotFoundException when the student is missing',
      () async {
        // Arrange
        when(() => repository.findStudentById(404))
            .thenAnswer((_) async => null);

        // Act
        final operation = manager.addGrade(404, 'math', 80);

        // Assert
        await expectLater(operation, throwsA(isA<StudentNotFoundException>()));
        verifyNever(() => repository.saveStudent(any()));
      },
    );

    test('rejects a score above 100 before accessing the repository', () async {
      // Arrange
      const invalidScore = 101;

      // Act
      final operation = manager.addGrade(1, 'math', invalidScore);

      // Assert
      await expectLater(operation, throwsArgumentError);
      verifyZeroInteractions(repository);
    });

    test('rejects a negative score before accessing the repository', () async {
      // Arrange
      const invalidScore = -1;

      // Act
      final operation = manager.addGrade(1, 'math', invalidScore);

      // Assert
      await expectLater(operation, throwsArgumentError);
      verifyZeroInteractions(repository);
    });

    test(
      'rejects an empty course ID before accessing the repository',
      () async {
        // Arrange
        const emptyCourse = '   ';

        // Act
        final operation = manager.addGrade(1, emptyCourse, 80);

        // Assert
        await expectLater(operation, throwsArgumentError);
        verifyZeroInteractions(repository);
      },
    );
  });

  group('CourseManager.getStudentReport', () {
    late MockStudentRepository repository;
    late CourseManager manager;

    setUp(() {
      repository = MockStudentRepository();
      manager = CourseManager(repository);
    });

    test('builds average, GPA, letter grade, and passing status', () async {
      // Arrange
      final student = Student(
        id: 5,
        name: 'Данило',
        grades: const [
          GradeEntry(courseId: 'math', score: 100),
          GradeEntry(courseId: 'dart', score: 80),
          GradeEntry(courseId: 'english', score: 90),
        ],
      );
      when(() => repository.findStudentById(5))
          .thenAnswer((_) async => student);

      // Act
      final report = await manager.getStudentReport(5);

      // Assert
      expect(report.student, student);
      expect(report.averageGrade, 90);
      expect(report.gpa, 4);
      expect(report.letterGrade, 'A');
      expect(report.isPassing, isTrue);
    });

    test('reports zero GPA and F for a student without grades', () async {
      // Arrange
      final student = Student(id: 6, name: 'Марія');
      when(() => repository.findStudentById(6))
          .thenAnswer((_) async => student);

      // Act
      final report = await manager.getStudentReport(6);

      // Assert
      expect(report.averageGrade, 0);
      expect(report.gpa, 0);
      expect(report.letterGrade, 'F');
      expect(report.isPassing, isFalse);
    });

    test('throws when a report is requested for an unknown student', () async {
      // Arrange
      when(() => repository.findStudentById(99)).thenAnswer((_) async => null);

      // Act
      final operation = manager.getStudentReport(99);

      // Assert
      await expectLater(operation, throwsA(isA<StudentNotFoundException>()));
    });
  });

  group('CourseManager.getTopStudents', () {
    late MockStudentRepository repository;
    late CourseManager manager;

    setUp(() {
      repository = MockStudentRepository();
      manager = CourseManager(repository);
    });

    test('sorts students by average grade from highest to lowest', () async {
      // Arrange
      final students = [
        Student(
          id: 1,
          name: 'Олена',
          grades: const [GradeEntry(courseId: 'math', score: 70)],
        ),
        Student(
          id: 2,
          name: 'Дмитро',
          grades: const [GradeEntry(courseId: 'math', score: 95)],
        ),
        Student(
          id: 3,
          name: 'Марія',
          grades: const [GradeEntry(courseId: 'math', score: 85)],
        ),
      ];
      when(() => repository.getAllStudents()).thenAnswer((_) async => students);

      // Act
      final result = await manager.getTopStudents(3);

      // Assert
      expect(result.map((student) => student.id), [2, 3, 1]);
      verify(() => repository.getAllStudents()).called(1);
    });

    test('returns only the requested number of top students', () async {
      // Arrange
      final students = [
        Student(
          id: 1,
          name: 'A',
          grades: const [GradeEntry(courseId: 'x', score: 90)],
        ),
        Student(
          id: 2,
          name: 'B',
          grades: const [GradeEntry(courseId: 'x', score: 80)],
        ),
      ];
      when(() => repository.getAllStudents()).thenAnswer((_) async => students);

      // Act
      final result = await manager.getTopStudents(1);

      // Assert
      expect(result, hasLength(1));
      expect(result.single.id, 1);
    });

    test('uses student ID to break equal-average ties', () async {
      // Arrange
      final students = [
        Student(
          id: 9,
          name: 'B',
          grades: const [GradeEntry(courseId: 'x', score: 80)],
        ),
        Student(
          id: 2,
          name: 'A',
          grades: const [GradeEntry(courseId: 'x', score: 80)],
        ),
      ];
      when(() => repository.getAllStudents()).thenAnswer((_) async => students);

      // Act
      final result = await manager.getTopStudents(2);

      // Assert
      expect(result.map((student) => student.id), [2, 9]);
    });

    test(
      'returns an empty list for a zero limit without a repository call',
      () async {
        // Arrange
        const limit = 0;

        // Act
        final result = await manager.getTopStudents(limit);

        // Assert
        expect(result, isEmpty);
        verifyZeroInteractions(repository);
      },
    );

    test('rejects a negative limit without a repository call', () async {
      // Arrange
      const limit = -1;

      // Act
      final operation = manager.getTopStudents(limit);

      // Assert
      await expectLater(operation, throwsArgumentError);
      verifyZeroInteractions(repository);
    });

    test(
      'returns an empty result when the repository has no students',
      () async {
        // Arrange
        when(() => repository.getAllStudents()).thenAnswer((_) async => []);

        // Act
        final result = await manager.getTopStudents(5);

        // Assert
        expect(result, isEmpty);
      },
    );
  });
}
