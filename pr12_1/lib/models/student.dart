import 'package:flutter/foundation.dart';

import 'grade_entry.dart';

class Student {
  Student({
    required this.id,
    required this.name,
    List<GradeEntry> grades = const [],
  }) : grades = List.unmodifiable(grades);

  final int id;
  final String name;
  final List<GradeEntry> grades;

  double get averageGrade {
    if (grades.isEmpty) return 0;
    final total = grades.fold<int>(0, (sum, entry) => sum + entry.score);
    return total / grades.length;
  }

  Student copyWith({String? name, List<GradeEntry>? grades}) =>
      Student(id: id, name: name ?? this.name, grades: grades ?? this.grades);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'grades': grades.map((grade) => grade.toJson()).toList(),
    'averageGrade': averageGrade,
  };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    grades: (json['grades'] as List<dynamic>? ?? const [])
        .map((entry) => GradeEntry.fromJson(entry as Map<String, dynamic>))
        .toList(),
  );

  @override
  bool operator ==(Object other) =>
      other is Student &&
      other.id == id &&
      other.name == name &&
      listEquals(other.grades, grades);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(grades));
}
