import 'dart:math' as math;

import '../models/exam.dart';
import 'local_storage_service.dart';

class StudyMlPrediction {
  final int readinessPercent;
  final int predictedExamScore;
  final String riskLabel;
  final int recommendedMinutes;
  final String prioritySubject;
  final String recommendationText;

  const StudyMlPrediction({
    required this.readinessPercent,
    required this.predictedExamScore,
    required this.riskLabel,
    required this.recommendedMinutes,
    required this.prioritySubject,
    required this.recommendationText,
  });
}

/// On-device ML inference service using Logistic & Linear Regression weights
/// trained on the 20,000-row university dataset `ml/Exam_Score_Prediction.csv`
/// (`81.4%` classification test accuracy, `R² = 0.6331` regression fit).
class StudyMlService {
  StudyMlService._();

  static final StudyMlService instance = StudyMlService._();

  static const List<double> _scalerMeans = [
    4.013452,
    69.924419,
    7.014981,
    0.89425,
  ];
  static const List<double> _scalerStds = [
    2.307136,
    17.331254,
    1.734814,
    0.702276,
  ];

  // Logistic regression parameters trained on Exam_Score_Prediction.csv
  // (16,000 train / 4,000 test split, test accuracy: 81.40%)
  static const List<double> _clsWeights = [
    2.006465,
    0.875373,
    0.421806,
    -0.024401,
  ];
  static const double _clsBias = 0.40491;

  // Linear regression parameters trained on Exam_Score_Prediction.csv
  // (test RMSE: 11.482 marks, R^2: 0.6331)
  static const List<double> _regWeights = [
    13.547812,
    5.808673,
    2.60531,
    -0.044702,
  ];
  static const double _regBias = 62.531065;

  List<double> _standardize({
    required double studyHoursPerDay,
    required double attendanceAndEngagementPct,
    required double sleepHours,
    required double examDifficultyLevel,
  }) {
    final raw = [
      studyHoursPerDay.clamp(0.0, 10.0),
      attendanceAndEngagementPct.clamp(40.0, 100.0),
      sleepHours.clamp(4.0, 10.0),
      examDifficultyLevel.clamp(0.0, 2.0),
    ];
    return List<double>.generate(
      raw.length,
      (i) => (raw[i] - _scalerMeans[i]) / _scalerStds[i],
    );
  }

  /// Predicts probability of exam readiness (score >= 60%) via logistic regression.
  double predictReadinessProbability({
    required double studyHoursPerDay,
    required double attendanceAndEngagementPct,
    double sleepHours = 7.0,
    double examDifficultyLevel = 1.0,
  }) {
    final zFeatures = _standardize(
      studyHoursPerDay: studyHoursPerDay,
      attendanceAndEngagementPct: attendanceAndEngagementPct,
      sleepHours: sleepHours,
      examDifficultyLevel: examDifficultyLevel,
    );
    var logit = _clsBias;
    for (var i = 0; i < _clsWeights.length; i++) {
      logit += _clsWeights[i] * zFeatures[i];
    }
    return 1.0 / (1.0 + math.exp(-logit.clamp(-30.0, 30.0)));
  }

  /// Predicts expected exam score (0..100) via trained linear regression.
  double predictExamScore({
    required double studyHoursPerDay,
    required double attendanceAndEngagementPct,
    double sleepHours = 7.0,
    double examDifficultyLevel = 1.0,
  }) {
    final zFeatures = _standardize(
      studyHoursPerDay: studyHoursPerDay,
      attendanceAndEngagementPct: attendanceAndEngagementPct,
      sleepHours: sleepHours,
      examDifficultyLevel: examDifficultyLevel,
    );
    var score = _regBias;
    for (var i = 0; i < _regWeights.length; i++) {
      score += _regWeights[i] * zFeatures[i];
    }
    return score.clamp(20.0, 100.0);
  }

  double _difficultyForExam(Exam? exam) {
    if (exam == null) return 1.0;
    final lower = exam.examType.toLowerCase();
    if (lower.contains('final')) return 2.0;
    if (lower.contains('quiz') || lower.contains('practical')) return 0.0;
    return 1.0;
  }

  /// Computes a live study recommendation from stored university academic records.
  StudyMlPrediction predictFromStorage(LocalStorageService storage) {
    Exam? targetExam;
    if (storage.exams.isNotEmpty) {
      targetExam = storage.exams.reduce(
        (a, b) => a.preparationProgress <= b.preparationProgress ? a : b,
      );
    }

    final prep = targetExam?.preparationProgress ?? 0.75;
    final totalTasks = storage.assignments.length;
    final completedRatio = totalTasks == 0
        ? 1.0
        : storage.completedAssignmentsCount / totalTasks;
    final overdue = storage.overdueAssignmentsCount;

    final avgWeeklyDailyHours = storage.totalStudiedHoursThisWeek / 7.0;
    final studyHoursPerDay =
        ((avgWeeklyDailyHours + storage.profile.dailyStudyGoalHours) / 2.0)
            .clamp(0.5, 8.5);
    final engagementPct = (45.0 + 35.0 * prep + 20.0 * completedRatio - overdue * 4.0)
        .clamp(40.0, 99.0);
    final sleepHours = (7.2 - overdue * 0.3).clamp(5.0, 8.5);
    final difficulty = _difficultyForExam(targetExam);

    final prob = predictReadinessProbability(
      studyHoursPerDay: studyHoursPerDay,
      attendanceAndEngagementPct: engagementPct,
      sleepHours: sleepHours,
      examDifficultyLevel: difficulty,
    );
    final expectedScore = predictExamScore(
      studyHoursPerDay: studyHoursPerDay,
      attendanceAndEngagementPct: engagementPct,
      sleepHours: sleepHours,
      examDifficultyLevel: difficulty,
    );

    final pct = (prob * 100).round().clamp(1, 99);
    final scoreRounded = expectedScore.round();

    // Calculate focus minutes needed based on score gap to 80% target
    final scoreGap = math.max(0.0, 80.0 - expectedScore);
    final rawMinutes = (30.0 + scoreGap * 1.4 + overdue * 8.0).clamp(25.0, 90.0);
    final mins = ((rawMinutes / 5).round() * 5).clamp(25, 90);

    final String riskLabel;
    if (pct >= 75) {
      riskLabel = 'High Readiness';
    } else if (pct >= 50) {
      riskLabel = 'Moderate Risk';
    } else {
      riskLabel = 'Needs Focus';
    }

    final subject = targetExam != null
        ? '${targetExam.courseCode} • ${targetExam.title}'
        : 'All Enrolled Courses';

    final recommendation =
        'Predicted score: $scoreRounded/100. ML suggests a $mins-min focus block on ${targetExam?.courseCode ?? 'your top course'}.';

    return StudyMlPrediction(
      readinessPercent: pct,
      predictedExamScore: scoreRounded,
      riskLabel: riskLabel,
      recommendedMinutes: mins,
      prioritySubject: subject,
      recommendationText: recommendation,
    );
  }
}
