class GradeCalculator {
  const GradeCalculator();

  double calculateAverage(List<int> grades) {
    if (grades.isEmpty) return 0;
    for (final grade in grades) {
      _validateScore(grade.toDouble());
    }
    return grades.reduce((left, right) => left + right) / grades.length;
  }

  double calculateGPA(List<int> grades) {
    final average = calculateAverage(grades);
    if (average >= 90) return 4;
    if (average >= 75) return 3;
    if (average >= 60) return 2;
    if (average >= 50) return 1;
    return 0;
  }

  String getLetterGrade(num score) {
    _validateScore(score.toDouble());
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  bool isPassingGrade(num score) {
    _validateScore(score.toDouble());
    return score >= 60;
  }

  void _validateScore(double score) {
    if (!score.isFinite || score < 0 || score > 100) {
      throw ArgumentError.value(
        score,
        'score',
        'Оцінка має бути від 0 до 100.',
      );
    }
  }
}
