import '../models/stress_data.dart';

enum StressLevel { low, moderate, high }

class StressAnalyzer {
  static StressLevel analyze(StressData data) {
    if (data.hrv < 48 && data.gsr > 2.6 && data.movement > 110) {
      return StressLevel.high;
    }
    if (data.hrv < 58 || data.gsr > 2.1) {
      return StressLevel.moderate;
    }
    return StressLevel.low;
  }
}