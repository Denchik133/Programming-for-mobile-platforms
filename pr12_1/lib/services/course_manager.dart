import '../models/grade_entry.dart';
import '../models/student.dart';
import 'grade_calculator.dart';
import 'student_repository.dart';

class StudentNotFoundException implements Exception {
  const StudentNotFoundException(this.studentId);

  final int studentId;

  @override
  String toString() => 'Студента з ID $studentId не знайдено.';
}

class StudentReport {
  const StudentReport({
    required this.student,
    required this.averageGrade,
    required this.gpa,
    required this.letterGrade,
    required this.isPassing,
  });

  final Student student;
  final double averageGrade;
  final double gpa;
  final String letterGrade;
  final bool isPassing;
}

class CourseManager {
  const CourseManager(
    this._repository, [
    this._calculator = const GradeCalculator(),
  ]);

  final StudentRepository _repository;
  final GradeCalculator _calculator;

  Future<Student> addGrade(int studentId, String courseId, int grade) async {
    final normalizedCourseId = courseId.trim();
    if (normalizedCourseId.isEmpty) {
      throw ArgumentError.value(
        courseId,
        'courseId',
        'Назва курсу обов’язкова.',
      );
    }
    _calculator.calculateAverage([grade]);
    final student = await _findStudent(studentId);
    final updated = student.copyWith(
      grades: [
        ...student.grades,
        GradeEntry(courseId: normalizedCourseId, score: grade),
      ],
    );
    await _repository.saveStudent(updated);
    return updated;
  }

  Future<StudentReport> getStudentReport(int studentId) async {
    final student = await _findStudent(studentId);
    final grades = student.grades.map((entry) => entry.score).toList();
    final average = _calculator.calculateAverage(grades);
    return StudentReport(
      student: student,
      averageGrade: average,
      gpa: _calculator.calculateGPA(grades),
      letterGrade: _calculator.getLetterGrade(average),
      isPassing: _calculator.isPassingGrade(average),
    );
  }

  Future<List<Student>> getTopStudents(int count) async {
    if (count < 0) {
      throw ArgumentError.value(
        count,
        'count',
        'Кількість не може бути від’ємною.',
      );
    }
    if (count == 0) return const [];
    final students = await _repository.getAllStudents();
    final sorted = [...students]
      ..sort((left, right) {
        final byAverage = right.averageGrade.compareTo(left.averageGrade);
        return byAverage != 0 ? byAverage : left.id.compareTo(right.id);
      });
    return List.unmodifiable(sorted.take(count));
  }

  Future<Student> _findStudent(int studentId) async {
    final student = await _repository.findStudentById(studentId);
    if (student == null) throw StudentNotFoundException(studentId);
    return student;
  }
}
