import 'package:flutter_test/flutter_test.dart';
import 'package:pr12_1/services/grade_calculator.dart';

void main() {
  group('GradeCalculator.calculateAverage', () {
    const calculator = GradeCalculator();

    test('calculates the average for several scores', () {
      // Arrange
      const grades = [70, 80, 90];

      // Act
      final average = calculator.calculateAverage(grades);

      // Assert
      expect(average, 80);
    });

    test('returns zero for an empty list', () {
      // Arrange
      const grades = <int>[];

      // Act
      final average = calculator.calculateAverage(grades);

      // Assert
      expect(average, 0);
    });

    test('returns zero when all scores are zero', () {
      // Arrange
      const grades = [0, 0, 0];

      // Act
      final average = calculator.calculateAverage(grades);

      // Assert
      expect(average, 0);
    });

    test('rejects a score above 100', () {
      // Arrange
      const grades = [80, 101];

      // Act
      double calculateInvalidAverage() => calculator.calculateAverage(grades);

      // Assert
      expect(calculateInvalidAverage, throwsArgumentError);
    });

    test('rejects a negative score', () {
      // Arrange
      const grades = [-1];

      // Act
      double calculateInvalidAverage() => calculator.calculateAverage(grades);

      // Assert
      expect(calculateInvalidAverage, throwsArgumentError);
    });
  });

  group('GradeCalculator.calculateGPA', () {
    const calculator = GradeCalculator();

    test('maps an average of 90 to GPA 4.0', () {
      // Arrange
      const grades = [90];

      // Act
      final gpa = calculator.calculateGPA(grades);

      // Assert
      expect(gpa, 4.0);
    });

    test('maps an average of 75 to GPA 3.0', () {
      // Arrange
      const grades = [75];

      // Act
      final gpa = calculator.calculateGPA(grades);

      // Assert
      expect(gpa, 3.0);
    });

    test('maps an average of 60 to GPA 2.0', () {
      // Arrange
      const grades = [60];

      // Act
      final gpa = calculator.calculateGPA(grades);

      // Assert
      expect(gpa, 2.0);
    });

    test('maps a score below 50 to GPA 0.0', () {
      // Arrange
      const grades = [40];

      // Act
      final gpa = calculator.calculateGPA(grades);

      // Assert
      expect(gpa, 0.0);
    });

    test('returns GPA 0.0 for an empty list', () {
      // Arrange
      const grades = <int>[];

      // Act
      final gpa = calculator.calculateGPA(grades);

      // Assert
      expect(gpa, 0.0);
    });
  });

  group('GradeCalculator.getLetterGrade', () {
    const calculator = GradeCalculator();

    test('returns A for 90 percent', () {
      // Arrange
      const score = 90;

      // Act
      final result = calculator.getLetterGrade(score);

      // Assert
      expect(result, 'A');
    });

    test('returns B for 80 percent', () {
      // Arrange
      const score = 80;

      // Act
      final result = calculator.getLetterGrade(score);

      // Assert
      expect(result, 'B');
    });

    test('returns C for 70 percent', () {
      // Arrange
      const score = 70;

      // Act
      final result = calculator.getLetterGrade(score);

      // Assert
      expect(result, 'C');
    });

    test('returns D for 60 percent', () {
      // Arrange
      const score = 60;

      // Act
      final result = calculator.getLetterGrade(score);

      // Assert
      expect(result, 'D');
    });

    test('returns F below 60 percent', () {
      // Arrange
      const score = 59;

      // Act
      final result = calculator.getLetterGrade(score);

      // Assert
      expect(result, 'F');
    });

    test('rejects a percentage above 100', () {
      // Arrange
      const score = 101;

      // Act
      String calculateInvalidLetterGrade() => calculator.getLetterGrade(score);

      // Assert
      expect(calculateInvalidLetterGrade, throwsArgumentError);
    });
  });

  group('GradeCalculator.isPassingGrade', () {
    const calculator = GradeCalculator();

    test('considers 60 percent a passing grade', () {
      // Arrange
      const score = 60;

      // Act
      final result = calculator.isPassingGrade(score);

      // Assert
      expect(result, isTrue);
    });

    test('considers 59 percent not passing', () {
      // Arrange
      const score = 59;

      // Act
      final result = calculator.isPassingGrade(score);

      // Assert
      expect(result, isFalse);
    });
  });
}
