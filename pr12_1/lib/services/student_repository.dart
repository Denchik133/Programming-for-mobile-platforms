import '../models/student.dart';

abstract interface class StudentRepository {
  Future<Student?> findStudentById(int studentId);
  Future<List<Student>> getAllStudents();
  Future<void> saveStudent(Student student);
}

class InMemoryStudentRepository implements StudentRepository {
  InMemoryStudentRepository(Iterable<Student> students)
    : _students = {for (final student in students) student.id: student};

  final Map<int, Student> _students;

  @override
  Future<Student?> findStudentById(int studentId) async => _students[studentId];

  @override
  Future<List<Student>> getAllStudents() async =>
      List.unmodifiable(_students.values);

  @override
  Future<void> saveStudent(Student student) async {
    _students[student.id] = student;
  }
}
