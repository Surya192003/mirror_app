class HealthData {
  final double sleepHours;      // hours of sleep last night
  final int steps;              // steps today
  final int exerciseMinutes;    // active minutes today
  final int calories;        // active calories burned

  HealthData({
    required this.sleepHours,
    required this.steps,
    required this.exerciseMinutes,
    required this.calories,
  });

  // Generate mock data for demo
  factory HealthData.mock() {
    final rand = DateTime.now().millisecondsSinceEpoch % 1000 / 1000.0;
    return HealthData(
      sleepHours: 6.0 + (rand * 3.0), // 6–9 hours
      steps: 3000 + (rand * 7000).toInt(), // 3k–10k
      exerciseMinutes: 15 + (rand * 45).toInt(), // 15–60 min
      calories: 150 + (rand * 350).toInt(), // 150–500 cal
    );
  }
}