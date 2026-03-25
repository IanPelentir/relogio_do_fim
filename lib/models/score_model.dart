class ScoreModel {
  final int totalScore;
  final String riskLevel;
  final int criticalCount;
  final int moderateCount;
  final int lowCount;

  ScoreModel({
    required this.totalScore,
    required this.riskLevel,
    required this.criticalCount,
    required this.moderateCount,
    required this.lowCount,
  });
}
