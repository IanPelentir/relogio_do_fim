import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../models/score_model.dart';

class ScoreController extends ChangeNotifier {
  ScoreModel? _currentScore;

  ScoreModel? get currentScore => _currentScore;

  void calculateScore(List<EventModel> events) {
    if (events.isEmpty) {
      _currentScore = ScoreModel(
        totalScore: 0,
        riskLevel: 'Unknown',
        criticalCount: 0,
        moderateCount: 0,
        lowCount: 0,
      );
      notifyListeners();
      return;
    }

    int criticalCount = 0;
    int highCount = 0;
    int moderateCount = 0;
    int lowCount = 0;

    for (var event in events) {
      switch (event.severity) {
        case 'critical':
          criticalCount++;
          break;
        case 'high':
          highCount++;
          break;
        case 'moderate':
          moderateCount++;
          break;
        case 'low':
          lowCount++;
          break;
      }
    }

    // Weights: Critical * 3, High * 2.5, Moderate * 2, Low * 1
    double rawScore = (criticalCount * 3) + (highCount * 2.5) + (moderateCount * 2) + (lowCount * 1);
    
    // Normalize logic (assuming 100 raw score = 100 normalized usually for ~30 critical events)
    // Here we'll just cap it at 100 for dramatic effect, or scale it.
    // Let's cap at 100.
    int finalScore = rawScore.round();
    if (finalScore > 100) finalScore = 100;

    String riskLevel = 'Low';
    if (finalScore <= 20) riskLevel = 'Low';
    else if (finalScore <= 40) riskLevel = 'Attention';
    else if (finalScore <= 60) riskLevel = 'Moderate';
    else if (finalScore <= 80) riskLevel = 'High';
    else riskLevel = 'Critical';

    _currentScore = ScoreModel(
      totalScore: finalScore,
      riskLevel: riskLevel,
      criticalCount: criticalCount,
      moderateCount: moderateCount + highCount, // Combine for UI simplicity if needed
      lowCount: lowCount,
    );

    notifyListeners();
  }
}
