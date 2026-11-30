class GradeEntry {
  const GradeEntry({required this.courseId, required this.score});

  final String courseId;
  final int score;

  Map<String, dynamic> toJson() => {'courseId': courseId, 'score': score};

  factory GradeEntry.fromJson(Map<String, dynamic> json) => GradeEntry(
    courseId: json['courseId'] as String,
    score: (json['score'] as num).toInt(),
  );

  @override
  bool operator ==(Object other) =>
      other is GradeEntry && other.courseId == courseId && other.score == score;

  @override
  int get hashCode => Object.hash(courseId, score);
}
